import '../../data/models/verb_model.dart';
import 'verb_helper.dart';

/// Structured result of parsing an English sentence.
class ParsedSentence {
  final String originalSentence;
  final String subject;
  final String auxiliary;
  final VerbModel verb;
  final String matchedVerbToken;
  final String remainder;
  final bool isNegative;
  final bool isInterrogative;
  final String punctuation;

  const ParsedSentence({
    required this.originalSentence,
    required this.subject,
    required this.auxiliary,
    required this.verb,
    this.matchedVerbToken = '',
    required this.remainder,
    required this.isNegative,
    required this.isInterrogative,
    this.punctuation = '.',
  });

  bool get isFirstPersonSingular => subject.trim().toLowerCase() == 'i';

  bool get isThirdPersonSingular {
    final s = subject.trim().toLowerCase();
    if (s == 'he' || s == 'she' || s == 'it') return true;
    if (s == 'i' || s == 'you' || s == 'we' || s == 'they') return false;
    // Check for plural 'and', 'the children', 'dogs' ending with s
    if (s.contains(' and ')) return false;
    if (s.endsWith('s') && !s.endsWith('ss')) return false;
    return true; // Singular nouns (e.g., 'Emma', 'the cat', 'mom')
  }

  bool get isPlural {
    final s = subject.trim().toLowerCase();
    if (s == 'we' || s == 'they' || s == 'you') return true;
    if (s.contains(' and ')) return true;
    if (s.endsWith('s') && !s.endsWith('ss')) return true;
    return false;
  }

  /// Returns the exact verb phrase string as written in the original sentence (for highlighting).
  String get originalVerbPhrase {
    final token = matchedVerbToken.isNotEmpty ? matchedVerbToken : verb.v1;
    if (auxiliary.isNotEmpty) {
      return isNegative ? '$auxiliary not $token' : '$auxiliary $token';
    }
    return token;
  }

  /// Infers (Period, Aspect, TenseLabel) of the original parsed sentence.
  (String period, String aspect, String label) detectTense() {
    final aux = auxiliary.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    final tok = matchedVerbToken.toLowerCase();

    if (aux.contains('will')) {
      if (aux.contains('have') && aux.contains('been')) {
        return ('Future', 'Perfect Continuous', 'Future Perfect Continuous');
      }
      if (aux.contains('have')) {
        return ('Future', 'Perfect', 'Future Perfect');
      }
      if (aux.contains('be')) {
        return ('Future', 'Continuous', 'Future Continuous');
      }
      return ('Future', 'Simple', 'Simple Future');
    }

    if (aux.contains('had')) {
      if (aux.contains('been')) {
        return ('Past', 'Perfect Continuous', 'Past Perfect Continuous');
      }
      return ('Past', 'Perfect', 'Past Perfect');
    }

    if (aux == 'was' || aux == 'were') {
      return ('Past', 'Continuous', 'Past Continuous');
    }

    if (aux == 'did') {
      return ('Past', 'Simple', 'Simple Past');
    }

    if (aux.contains('has') || aux.contains('have')) {
      if (aux.contains('been')) {
        return ('Present', 'Perfect Continuous', 'Present Perfect Continuous');
      }
      return ('Present', 'Perfect', 'Present Perfect');
    }

    if (aux == 'am' || aux == 'is' || aux == 'are') {
      return ('Present', 'Continuous', 'Present Continuous');
    }

    if (tok.isNotEmpty &&
        tok == verb.v2.toLowerCase() &&
        tok != verb.v1.toLowerCase()) {
      return ('Past', 'Simple', 'Simple Past');
    }

    return ('Present', 'Simple', 'Simple Present');
  }
}

/// Rule-based parser that identifies Subject, Helping Verb, Main Verb, and Remainder.
class SentenceParser {
  final VerbHelper verbHelper;

  SentenceParser({required this.verbHelper});

  ParsedSentence? parse(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;

    var punct = '.';
    if (text.endsWith('?')) {
      punct = '?';
      text = text.substring(0, text.length - 1).trim();
    } else if (text.endsWith('!')) {
      punct = '!';
      text = text.substring(0, text.length - 1).trim();
    } else if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1).trim();
    }

    final isInterrogative = punct == '?';
    final words = text.split(RegExp(r'\s+'));
    if (words.isEmpty) return null;

    // Check negation
    final isNegative = words.any((w) =>
        w.toLowerCase() == 'not' ||
        w.toLowerCase() == "n't" ||
        w.toLowerCase().endsWith("n't"));

    // Collect all main verb candidates (excluding pure auxiliaries like is, are, have, will, do)
    final candidates = <({int index, VerbModel verb})>[];

    for (var i = 0; i < words.length; i++) {
      final cleanWord = words[i].replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
      if (_isPureAuxiliary(cleanWord) && i < words.length - 1) {
        continue;
      }
      final v = verbHelper.findVerb(cleanWord);
      if (v != null) {
        candidates.add((index: i, verb: v));
      }
    }

    // Fallback: if no dictionary verb matched (e.g., user typed a rare regular verb),
    // infer regular conjugations cleanly from morphology / sentence position.
    if (candidates.isEmpty) {
      final fallback = _inferFallbackVerb(words);
      if (fallback != null) {
        candidates.add(fallback);
      } else {
        return null;
      }
    }

    // Disambiguate main action verb:
    // 1. In declarative English statements, if the first candidate is at index 0 and there are
    // subsequent candidates, the first candidate is a noun subject (e.g. "Water freezes", "Leaves fall").
    var chosen = candidates.first;
    if (chosen.index == 0 && candidates.length > 1) {
      chosen = candidates[1];
    }

    // 2. If the chosen candidate is immediately preceded by an adjective or determiner,
    // and there is another verb candidate later in the sentence, it is part of a compound
    // noun phrase (e.g., "Cold water freezes", "Golden leaves fall").
    if (candidates.length > 1 && chosen.index > 0) {
      final prevWord = words[chosen.index - 1].toLowerCase();
      const determinersAndAdjectives = {
        'cold', 'hot', 'warm', 'fresh', 'sweet', 'golden', 'green', 'clean', 'dirty',
        'the', 'a', 'an', 'this', 'that', 'these', 'those', 'my', 'your', 'his', 'her', 'our', 'their'
      };
      if (determinersAndAdjectives.contains(prevWord)) {
        final nextCandidate = candidates.firstWhere(
          (c) => c.index > chosen.index,
          orElse: () => chosen,
        );
        if (nextCandidate != chosen) {
          chosen = nextCandidate;
        }
      }
    }

    final verbIdx = chosen.index;
    final foundVerb = chosen.verb;
    final matchedToken = words[verbIdx].replaceAll(RegExp(r'[^a-zA-Z]'), '');

    // Split words before verb into subject & auxiliary
    final beforeWords = words.sublist(0, verbIdx);
    final remainderWords = words.sublist(verbIdx + 1);
    final remainder = remainderWords.join(' ');

    String detectedAux = '';
    final subjectWords = <String>[];

    for (var i = 0; i < beforeWords.length; i++) {
      final w = beforeWords[i].toLowerCase();
      if (w == 'not' || w == "n't") continue;

      if (_isPureAuxiliary(w)) {
        detectedAux = detectedAux.isEmpty ? w : '$detectedAux $w';
      } else {
        subjectWords.add(beforeWords[i]);
      }
    }

    var subject = subjectWords.join(' ').trim();
    if (subject.isEmpty) {
      subject = 'I'; // Default fallback subject
    }

    // Capitalize first letter of subject
    subject = subject.substring(0, 1).toUpperCase() + (subject.length > 1 ? subject.substring(1) : '');

    return ParsedSentence(
      originalSentence: input,
      subject: subject,
      auxiliary: detectedAux,
      verb: foundVerb,
      matchedVerbToken: matchedToken,
      remainder: remainder,
      isNegative: isNegative,
      isInterrogative: isInterrogative,
      punctuation: punct,
    );
  }

  ({int index, VerbModel verb})? _inferFallbackVerb(List<String> words) {
    if (words.isEmpty) return null;

    // 1. Check right after any auxiliary (e.g., "is doodling", "will doodle")
    for (var i = 0; i < words.length - 1; i++) {
      final cur = words[i].replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
      if (_isPureAuxiliary(cur)) {
        final nextIdx = (words[i + 1].toLowerCase() == 'not' && i + 2 < words.length)
            ? i + 2
            : i + 1;
        final nextClean = words[nextIdx].replaceAll(RegExp(r'[^a-zA-Z]'), '');
        if (nextClean.length >= 2 && !_isPureAuxiliary(nextClean)) {
          return (index: nextIdx, verb: VerbHelper.inferRegularVerb(nextClean));
        }
      }
    }

    // 2. Check for regular inflection suffixes (-ed, -ing, -s) after word 0
    for (var i = 1; i < words.length; i++) {
      final clean = words[i].replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
      if (clean.length >= 3 &&
          (clean.endsWith('ed') ||
              clean.endsWith('ing') ||
              (clean.endsWith('s') && !clean.endsWith('ss')))) {
        return (index: i, verb: VerbHelper.inferRegularVerb(clean));
      }
    }

    // 3. Position heuristic: if >= 2 words, second non-determiner word is likely the predicate verb
    if (words.length >= 2) {
      final firstClean = words[0].toLowerCase();
      final idx = (firstClean == 'the' ||
              firstClean == 'a' ||
              firstClean == 'an' ||
              firstClean == 'my' ||
              firstClean == 'her' ||
              firstClean == 'his') &&
          words.length >= 3
          ? 2
          : 1;
      final candidate = words[idx].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (candidate.length >= 2) {
        return (index: idx, verb: VerbHelper.inferRegularVerb(candidate));
      }
    }

    return null;
  }

  bool _isPureAuxiliary(String word) {
    const list = [
      'am', 'is', 'are', 'was', 'were', 'have', 'has', 'had',
      'will', 'do', 'does', 'did', 'been', 'be'
    ];
    return list.contains(word.toLowerCase());
  }
}

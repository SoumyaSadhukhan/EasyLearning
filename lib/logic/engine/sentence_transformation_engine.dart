import 'sentence_parser.dart';
import 'verb_helper.dart';

class HighlightSpan {
  final String text;
  final bool isChanged;

  const HighlightSpan(this.text, {this.isChanged = false});
}

class TransformationResult {
  final String originalSentence;
  final String targetTenseId;
  final String targetTenseName;
  final String transformedSentence;
  final String verbChanges;
  final List<HighlightSpan> highlightedTokens;
  final String explanation;

  const TransformationResult({
    required this.originalSentence,
    required this.targetTenseId,
    required this.targetTenseName,
    required this.transformedSentence,
    required this.verbChanges,
    required this.highlightedTokens,
    required this.explanation,
  });
}

class EvaluationResult {
  final bool isCorrect;
  final String expectedSentence;
  final String childAnswer;
  final String feedback;
  final String explanation;
  final List<HighlightSpan> highlightedChanges;

  const EvaluationResult({
    required this.isCorrect,
    required this.expectedSentence,
    required this.childAnswer,
    required this.feedback,
    required this.explanation,
    required this.highlightedChanges,
  });
}

/// Rule-based Sentence Transformation Engine across all 12 English tenses.
class SentenceTransformationEngine {
  final SentenceParser parser;
  final VerbHelper verbHelper;

  SentenceTransformationEngine({
    SentenceParser? parser,
    VerbHelper? verbHelper,
  })  : verbHelper = verbHelper ?? VerbHelper(),
        parser = parser ?? SentenceParser(verbHelper: verbHelper ?? VerbHelper());

  /// Transforms a sentence into the specified target tense.
  TransformationResult transform({
    required String inputSentence,
    required String targetTenseId,
    bool? forceNegative,
    bool? forceQuestion,
  }) {
    final parsed = parser.parse(inputSentence);
    if (parsed == null) {
      return TransformationResult(
        originalSentence: inputSentence,
        targetTenseId: targetTenseId,
        targetTenseName: _formatTenseName(targetTenseId),
        transformedSentence: inputSentence,
        verbChanges: 'None',
        highlightedTokens: [HighlightSpan(inputSentence)],
        explanation: 'Could not identify a recognized action verb in this sentence.',
      );
    }

    final isNeg = forceNegative ?? parsed.isNegative;
    final isQ = forceQuestion ?? parsed.isInterrogative;

    final verb = parsed.verb;
    final subject = parsed.subject;
    final remainder = parsed.remainder.isNotEmpty ? ' ${parsed.remainder}' : '';

    String verbPhrase = '';
    String explanation = '';

    switch (targetTenseId) {
      // 1. Simple Present
      case 'simple_present':
        if (isQ) {
          final aux = parsed.isThirdPersonSingular ? 'Does' : 'Do';
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = '$aux $sLower ${verb.v1}';
          explanation = 'For Simple Present questions, use Do/Does + base verb.';
        } else if (isNeg) {
          final aux = parsed.isThirdPersonSingular ? 'does not' : 'do not';
          verbPhrase = '$subject $aux ${verb.v1}';
          explanation = 'For Simple Present negatives, use do/does not + base verb.';
        } else {
          final form = parsed.isThirdPersonSingular ? verb.vS : verb.v1;
          verbPhrase = '$subject $form';
          explanation = parsed.isThirdPersonSingular
              ? 'With ${parsed.subject} (singular), we add -s or -es to the verb (${verb.vS}).'
              : 'With ${parsed.subject}, we use the base verb (${verb.v1}).';
        }
        break;

      // 2. Present Continuous
      case 'present_continuous':
        final aux = parsed.isFirstPersonSingular
            ? 'am'
            : (parsed.isThirdPersonSingular ? 'is' : 'are');
        if (isQ) {
          final auxCap = aux.substring(0, 1).toUpperCase() + aux.substring(1);
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = '$auxCap $sLower ${verb.vIng}';
        } else if (isNeg) {
          verbPhrase = '$subject $aux not ${verb.vIng}';
        } else {
          verbPhrase = '$subject $aux ${verb.vIng}';
        }
        explanation = 'Present Continuous uses $aux + verb-ing (${verb.vIng}) for actions happening right now.';
        break;

      // 3. Present Perfect
      case 'present_perfect':
        final aux = parsed.isThirdPersonSingular ? 'has' : 'have';
        if (isQ) {
          final auxCap = aux.substring(0, 1).toUpperCase() + aux.substring(1);
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = '$auxCap $sLower ${verb.v3}';
        } else if (isNeg) {
          verbPhrase = '$subject $aux not ${verb.v3}';
        } else {
          verbPhrase = '$subject $aux ${verb.v3}';
        }
        explanation = 'Present Perfect uses $aux + V3 (${verb.v3}) for finished actions that connect to now.';
        break;

      // 4. Present Perfect Continuous
      case 'present_perfect_continuous':
        final aux = parsed.isThirdPersonSingular ? 'has been' : 'have been';
        if (isQ) {
          final first = parsed.isThirdPersonSingular ? 'Has' : 'Have';
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = '$first $sLower been ${verb.vIng}';
        } else if (isNeg) {
          final first = parsed.isThirdPersonSingular ? 'has not been' : 'have not been';
          verbPhrase = '$subject $first ${verb.vIng}';
        } else {
          verbPhrase = '$subject $aux ${verb.vIng}';
        }
        explanation = 'Present Perfect Continuous uses $aux + verb-ing (${verb.vIng}) for actions ongoing over time.';
        break;

      // 5. Simple Past
      case 'simple_past':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Did $sLower ${verb.v1}';
          explanation = 'For Simple Past questions, use Did + base verb.';
        } else if (isNeg) {
          verbPhrase = '$subject did not ${verb.v1}';
          explanation = 'For Simple Past negatives, use did not + base verb.';
        } else {
          verbPhrase = '$subject ${verb.v2}';
          explanation = 'Simple Past uses the past form V2 (${verb.v2}) for yesterday\'s actions.';
        }
        break;

      // 6. Past Continuous
      case 'past_continuous':
        final aux = (parsed.isFirstPersonSingular || parsed.isThirdPersonSingular)
            ? 'was'
            : 'were';
        if (isQ) {
          final auxCap = aux.substring(0, 1).toUpperCase() + aux.substring(1);
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = '$auxCap $sLower ${verb.vIng}';
        } else if (isNeg) {
          verbPhrase = '$subject $aux not ${verb.vIng}';
        } else {
          verbPhrase = '$subject $aux ${verb.vIng}';
        }
        explanation = 'Past Continuous uses $aux + verb-ing (${verb.vIng}) for actions in progress in the past.';
        break;

      // 7. Past Perfect
      case 'past_perfect':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Had $sLower ${verb.v3}';
        } else if (isNeg) {
          verbPhrase = '$subject had not ${verb.v3}';
        } else {
          verbPhrase = '$subject had ${verb.v3}';
        }
        explanation = 'Past Perfect uses had + V3 (${verb.v3}) for the earlier of two past actions.';
        break;

      // 8. Past Perfect Continuous
      case 'past_perfect_continuous':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Had $sLower been ${verb.vIng}';
        } else if (isNeg) {
          verbPhrase = '$subject had not been ${verb.vIng}';
        } else {
          verbPhrase = '$subject had been ${verb.vIng}';
        }
        explanation = 'Past Perfect Continuous uses had been + verb-ing (${verb.vIng}).';
        break;

      // 9. Simple Future
      case 'simple_future':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Will $sLower ${verb.v1}';
        } else if (isNeg) {
          verbPhrase = '$subject will not ${verb.v1}';
        } else {
          verbPhrase = '$subject will ${verb.v1}';
        }
        explanation = 'Simple Future uses will + base verb (${verb.v1}) for future actions.';
        break;

      // 10. Future Continuous
      case 'future_continuous':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Will $sLower be ${verb.vIng}';
        } else if (isNeg) {
          verbPhrase = '$subject will not be ${verb.vIng}';
        } else {
          verbPhrase = '$subject will be ${verb.vIng}';
        }
        explanation = 'Future Continuous uses will be + verb-ing (${verb.vIng}).';
        break;

      // 11. Future Perfect
      case 'future_perfect':
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Will $sLower have ${verb.v3}';
        } else if (isNeg) {
          verbPhrase = '$subject will not have ${verb.v3}';
        } else {
          verbPhrase = '$subject will have ${verb.v3}';
        }
        explanation = 'Future Perfect uses will have + V3 (${verb.v3}) for actions finished by a future time.';
        break;

      // 12. Future Perfect Continuous
      case 'future_perfect_continuous':
      default:
        if (isQ) {
          final sLower = subject.toLowerCase() == 'i' ? 'I' : subject.toLowerCase();
          verbPhrase = 'Will $sLower have been ${verb.vIng}';
        } else if (isNeg) {
          verbPhrase = '$subject will not have been ${verb.vIng}';
        } else {
          verbPhrase = '$subject will have been ${verb.vIng}';
        }
        explanation = 'Future Perfect Continuous uses will have been + verb-ing (${verb.vIng}).';
        break;
    }

    final punctuation = isQ ? '?' : '.';
    final fullSentence = '$verbPhrase$remainder$punctuation';

    // Build highlighted tokens
    final spans = _buildHighlightSpans(fullSentence, verbPhrase);

    return TransformationResult(
      originalSentence: inputSentence,
      targetTenseId: targetTenseId,
      targetTenseName: _formatTenseName(targetTenseId),
      transformedSentence: fullSentence,
      verbChanges: '${parsed.verb.v1} -> ${_extractVerbPart(verbPhrase, subject)}',
      highlightedTokens: spans,
      explanation: explanation,
    );
  }

  /// Checks child's answer against the expected transformation.
  EvaluationResult checkChildAnswer({
    required String inputSentence,
    required String targetTenseId,
    required String childAnswer,
  }) {
    final expected = transform(
      inputSentence: inputSentence,
      targetTenseId: targetTenseId,
    );

    final cleanChild = _normalize(childAnswer);
    final cleanExpected = _normalize(expected.transformedSentence);

    final isCorrect = cleanChild == cleanExpected;
    final feedback = isCorrect
        ? 'Superstar! That is completely correct! 🌟🎉'
        : 'Nice effort! Check the verb and helping words below.';

    return EvaluationResult(
      isCorrect: isCorrect,
      expectedSentence: expected.transformedSentence,
      childAnswer: childAnswer.trim(),
      feedback: feedback,
      explanation: expected.explanation,
      highlightedChanges: expected.highlightedTokens,
    );
  }

  String _normalize(String s) {
    return s
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[.,?!]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  String _formatTenseName(String tenseId) {
    return tenseId
        .split('_')
        .map((w) => w.substring(0, 1).toUpperCase() + w.substring(1))
        .join(' ');
  }

  String _extractVerbPart(String phrase, String subject) {
    if (phrase.startsWith('$subject ')) {
      return phrase.substring(subject.length + 1);
    }
    return phrase;
  }

  List<HighlightSpan> _buildHighlightSpans(String fullSentence, String verbPhrase) {
    // Break into Subject, Verb Phrase, Remainder
    final words = fullSentence.split(' ');
    final spans = <HighlightSpan>[];

    for (var i = 0; i < words.length; i++) {
      final w = words[i];
      // If word is part of the helping or conjugated verb, highlight it
      final isVerbPart = _isVerbToken(w);
      spans.add(HighlightSpan('$w ', isChanged: isVerbPart));
    }
    return spans;
  }

  bool _isVerbToken(String word) {
    final clean = word.replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
    const helpers = [
      'am', 'is', 'are', 'was', 'were', 'have', 'has', 'had',
      'will', 'been', 'be', 'do', 'does', 'did', 'not'
    ];
    if (helpers.contains(clean)) return true;
    return verbHelper.isVerb(clean);
  }
}

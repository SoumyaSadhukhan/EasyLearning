/// Model representing an English Tense topic with formulas and patterns.
class TenseModel {
  final String id;
  final String name;
  final String timePeriod; // 'Present', 'Past', 'Future'
  final String kidTitle;
  final String formulaPositive;
  final String formulaNegative;
  final String formulaInterrogative;
  final String theory;
  final String kidRule;
  final List<String> timeClues;
  final List<String> positiveExamples;
  final List<String> negativeExamples;
  final List<String> interrogativeExamples;
  final List<TensePracticeModel> practiceSentences;

  const TenseModel({
    required this.id,
    required this.name,
    required this.timePeriod,
    required this.kidTitle,
    required this.formulaPositive,
    required this.formulaNegative,
    required this.formulaInterrogative,
    required this.theory,
    required this.kidRule,
    required this.timeClues,
    required this.positiveExamples,
    required this.negativeExamples,
    required this.interrogativeExamples,
    required this.practiceSentences,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'time_period': timePeriod,
        'kid_title': kidTitle,
        'formula_positive': formulaPositive,
        'formula_negative': formulaNegative,
        'formula_interrogative': formulaInterrogative,
        'theory': theory,
        'kid_rule': kidRule,
        'time_clues': timeClues,
        'positive_examples': positiveExamples,
        'negative_examples': negativeExamples,
        'interrogative_examples': interrogativeExamples,
        'practice_sentences':
            practiceSentences.map((p) => p.toJson()).toList(),
      };

  factory TenseModel.fromJson(Map<String, dynamic> json) => TenseModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        timePeriod: json['time_period'] as String? ?? 'Present',
        kidTitle: json['kid_title'] as String? ?? '',
        formulaPositive: json['formula_positive'] as String? ?? '',
        formulaNegative: json['formula_negative'] as String? ?? '',
        formulaInterrogative: json['formula_interrogative'] as String? ?? '',
        theory: json['theory'] as String? ?? '',
        kidRule: json['kid_rule'] as String? ?? '',
        timeClues: (json['time_clues'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        positiveExamples: (json['positive_examples'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        negativeExamples: (json['negative_examples'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        interrogativeExamples: (json['interrogative_examples'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        practiceSentences: (json['practice_sentences'] as List<dynamic>?)
                ?.map((p) =>
                    TensePracticeModel.fromJson(p as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class TensePracticeModel {
  final String sentence;
  final String answer;
  final String explanation;

  const TensePracticeModel({
    required this.sentence,
    required this.answer,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'sentence': sentence,
        'answer': answer,
        'explanation': explanation,
      };

  factory TensePracticeModel.fromJson(Map<String, dynamic> json) =>
      TensePracticeModel(
        sentence: json['sentence'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
      );
}

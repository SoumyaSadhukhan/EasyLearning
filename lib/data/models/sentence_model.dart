/// Model representing a practice sentence in the sentence transformation system.
class TransformationSentenceModel {
  final String id;
  final String sentence;
  final String category;
  final String baseTense;
  final String subject;
  final String verb;
  final String type; // 'affirmative', 'negative', 'interrogative'
  final bool isCustom;

  const TransformationSentenceModel({
    required this.id,
    required this.sentence,
    required this.category,
    required this.baseTense,
    required this.subject,
    required this.verb,
    required this.type,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sentence': sentence,
        'category': category,
        'base_tense': baseTense,
        'subject': subject,
        'verb': verb,
        'type': type,
        'is_custom': isCustom,
      };

  factory TransformationSentenceModel.fromJson(Map<String, dynamic> json) =>
      TransformationSentenceModel(
        id: json['id'] as String? ?? '',
        sentence: json['sentence'] as String? ?? '',
        category: json['category'] as String? ?? 'General',
        baseTense: json['base_tense'] as String? ?? 'simple_present',
        subject: json['subject'] as String? ?? '',
        verb: json['verb'] as String? ?? '',
        type: json['type'] as String? ?? 'affirmative',
        isCustom: json['is_custom'] as bool? ?? false,
      );

  TransformationSentenceModel copyWith({
    String? id,
    String? sentence,
    String? category,
    String? baseTense,
    String? subject,
    String? verb,
    String? type,
    bool? isCustom,
  }) =>
      TransformationSentenceModel(
        id: id ?? this.id,
        sentence: sentence ?? this.sentence,
        category: category ?? this.category,
        baseTense: baseTense ?? this.baseTense,
        subject: subject ?? this.subject,
        verb: verb ?? this.verb,
        type: type ?? this.type,
        isCustom: isCustom ?? this.isCustom,
      );
}

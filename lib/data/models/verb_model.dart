/// Verb entry with all 5 conjugations and structured Simple Present sentence components.
class VerbModel {
  final int id;
  final String v1;
  final String v2;
  final String v3;
  final String vIng;
  final String vS;
  final bool isRegular;
  final String subject;
  final String remainder;
  final bool isThirdPersonSingular;
  final String definition;
  final String example;

  const VerbModel({
    this.id = 0,
    required this.v1,
    required this.v2,
    required this.v3,
    required this.vIng,
    required this.vS,
    required this.isRegular,
    this.subject = 'Lily',
    this.remainder = '',
    this.isThirdPersonSingular = true,
    required this.definition,
    required this.example,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'v1': v1,
        'v2': v2,
        'v3': v3,
        'v_ing': vIng,
        'v_s': vS,
        'is_regular': isRegular,
        'subject': subject,
        'remainder': remainder,
        'is_3ps': isThirdPersonSingular,
        'definition': definition,
        'example': example,
      };

  factory VerbModel.fromJson(Map<String, dynamic> json) {
    final subj = (json['subject'] as String? ?? '').trim();
    return VerbModel(
      id: json['id'] as int? ?? 0,
      v1: json['v1'] as String? ?? '',
      v2: json['v2'] as String? ?? '',
      v3: json['v3'] as String? ?? '',
      vIng: json['v_ing'] as String? ?? '',
      vS: json['v_s'] as String? ?? '',
      isRegular: json['is_regular'] as bool? ?? false,
      subject: subj.isEmpty ? 'Lily' : subj,
      remainder: json['remainder'] as String? ?? '',
      isThirdPersonSingular: json['is_3ps'] as bool? ??
          (subj.toLowerCase() != 'i' &&
              subj.toLowerCase() != 'we' &&
              subj.toLowerCase() != 'they' &&
              subj.toLowerCase() != 'you'),
      definition: json['definition'] as String? ?? '',
      example: json['example'] as String? ?? '',
    );
  }
}

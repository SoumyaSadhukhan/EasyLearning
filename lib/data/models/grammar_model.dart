/// Model representing a grammar topic lesson in EasyLearning.
class GrammarTopicModel {
  final String id;
  final String title;
  final String category;
  final String icon;
  final String color;
  final String summary;
  final String theory;
  final String kidTip;
  final List<String> rules;
  final List<GrammarExampleModel> examples;

  const GrammarTopicModel({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.color,
    required this.summary,
    required this.theory,
    required this.kidTip,
    required this.rules,
    required this.examples,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'icon': icon,
        'color': color,
        'summary': summary,
        'theory': theory,
        'kid_tip': kidTip,
        'rules': rules,
        'examples': examples.map((e) => e.toJson()).toList(),
      };

  factory GrammarTopicModel.fromJson(Map<String, dynamic> json) =>
      GrammarTopicModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        icon: json['icon'] as String? ?? 'book',
        color: json['color'] as String? ?? '#4A90E2',
        summary: json['summary'] as String? ?? '',
        theory: json['theory'] as String? ?? '',
        kidTip: json['kid_tip'] as String? ?? '',
        rules: (json['rules'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        examples: (json['examples'] as List<dynamic>?)
                ?.map((e) =>
                    GrammarExampleModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class GrammarExampleModel {
  final String sentence;
  final String highlight;

  const GrammarExampleModel({
    required this.sentence,
    required this.highlight,
  });

  Map<String, dynamic> toJson() => {
        'sentence': sentence,
        'highlight': highlight,
      };

  factory GrammarExampleModel.fromJson(Map<String, dynamic> json) =>
      GrammarExampleModel(
        sentence: json['sentence'] as String? ?? '',
        highlight: json['highlight'] as String? ?? '',
      );
}

/// Model representing a daily quest/task.
class DailyTaskModel {
  final String id;
  final String title;
  final String description;
  final int targetCount;
  final int currentCount;
  final int pointsReward;
  final bool isCompleted;
  final String type; // 'quiz_tenses', 'transformation', 'lesson_read', 'quiz_verbs'

  const DailyTaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    required this.currentCount,
    required this.pointsReward,
    required this.isCompleted,
    required this.type,
  });

  DailyTaskModel copyWith({
    String? id,
    String? title,
    String? description,
    int? targetCount,
    int? currentCount,
    int? pointsReward,
    bool? isCompleted,
    String? type,
  }) {
    return DailyTaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
      pointsReward: pointsReward ?? this.pointsReward,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
    );
  }

  double get progressRatio =>
      targetCount == 0 ? 1.0 : (currentCount / targetCount).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'target_count': targetCount,
        'current_count': currentCount,
        'points_reward': pointsReward,
        'is_completed': isCompleted,
        'type': type,
      };

  factory DailyTaskModel.fromJson(Map<String, dynamic> json) => DailyTaskModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        targetCount: json['target_count'] as int? ?? 1,
        currentCount: json['current_count'] as int? ?? 0,
        pointsReward: json['points_reward'] as int? ?? 20,
        isCompleted: json['is_completed'] as bool? ?? false,
        type: json['type'] as String? ?? 'general',
      );
}

/// Model representing an achievement badge.
class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final int targetValue;
  final int currentValue;
  final bool isUnlocked;
  final String? unlockedAt;
  final String category;

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.targetValue,
    required this.currentValue,
    required this.isUnlocked,
    this.unlockedAt,
    required this.category,
  });

  AchievementModel copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    int? targetValue,
    int? currentValue,
    bool? isUnlocked,
    String? unlockedAt,
    String? category,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      category: category ?? this.category,
    );
  }

  double get progressRatio =>
      targetValue == 0 ? 1.0 : (currentValue / targetValue).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'icon_name': iconName,
        'target_value': targetValue,
        'current_value': currentValue,
        'is_unlocked': isUnlocked,
        'unlocked_at': unlockedAt,
        'category': category,
      };

  factory AchievementModel.fromJson(Map<String, dynamic> json) =>
      AchievementModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        iconName: json['icon_name'] as String? ?? 'emoji_events',
        targetValue: json['target_value'] as int? ?? 1,
        currentValue: json['current_value'] as int? ?? 0,
        isUnlocked: json['is_unlocked'] as bool? ?? false,
        unlockedAt: json['unlocked_at'] as String?,
        category: json['category'] as String? ?? 'general',
      );
}

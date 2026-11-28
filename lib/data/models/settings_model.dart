/// Application settings configuration model.
class SettingsModel {
  final bool soundEffectsEnabled;
  final bool hapticFeedbackEnabled;
  final bool childFriendlyMode;
  final double fontSizeScale;
  final String appTheme;
  final bool dailyReminderEnabled;
  final String? lastBackupDate;

  const SettingsModel({
    required this.soundEffectsEnabled,
    required this.hapticFeedbackEnabled,
    required this.childFriendlyMode,
    required this.fontSizeScale,
    required this.appTheme,
    required this.dailyReminderEnabled,
    this.lastBackupDate,
  });

  SettingsModel copyWith({
    bool? soundEffectsEnabled,
    bool? hapticFeedbackEnabled,
    bool? childFriendlyMode,
    double? fontSizeScale,
    String? appTheme,
    bool? dailyReminderEnabled,
    String? lastBackupDate,
  }) {
    return SettingsModel(
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      hapticFeedbackEnabled:
          hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      childFriendlyMode: childFriendlyMode ?? this.childFriendlyMode,
      fontSizeScale: fontSizeScale ?? this.fontSizeScale,
      appTheme: appTheme ?? this.appTheme,
      dailyReminderEnabled:
          dailyReminderEnabled ?? this.dailyReminderEnabled,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'sound_effects_enabled': soundEffectsEnabled,
        'haptic_feedback_enabled': hapticFeedbackEnabled,
        'child_friendly_mode': childFriendlyMode,
        'font_size_scale': fontSizeScale,
        'app_theme': appTheme,
        'daily_reminder_enabled': dailyReminderEnabled,
        'last_backup_date': lastBackupDate,
      };

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
        soundEffectsEnabled: json['sound_effects_enabled'] as bool? ?? true,
        hapticFeedbackEnabled: json['haptic_feedback_enabled'] as bool? ?? true,
        childFriendlyMode: json['child_friendly_mode'] as bool? ?? true,
        fontSizeScale: (json['font_size_scale'] as num?)?.toDouble() ?? 1.0,
        appTheme: json['app_theme'] as String? ?? 'colorful',
        dailyReminderEnabled: json['daily_reminder_enabled'] as bool? ?? true,
        lastBackupDate: json['last_backup_date'] as String?,
      );
}

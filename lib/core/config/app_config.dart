/// Application Configuration for EasyLearning.
/// 
/// Contains default credentials, file names, schema versions, and offline parameters.
class AppConfig {
  static const String appName = 'Easy Learning';
  static const String appVersion = '1.0.0';

  // Global offline login default credentials
  static const String defaultUsername = 'student';
  static const String defaultPassword = 'easy123';

  // PBKDF2 hashing parameters
  static const int pbkdf2Iterations = 10000;
  static const int saltLengthBytes = 16;
  static const int keyLengthBits = 256;

  // Schema Versions
  static const int currentSchemaVersion = 2;

  // File names
  static const String fileGrammar = 'grammar.json';
  static const String fileTense = 'tense.json';
  static const String fileVerbs = 'verbs.json';
  static const String fileExamples = 'examples.json';
  static const String fileQuiz = 'quiz.json';
  static const String fileDailyTasks = 'daily_tasks.json';
  static const String fileAchievements = 'achievements.json';
  static const String fileUser = 'user.json';
  static const String fileProgress = 'progress.json';
  static const String fileRewards = 'rewards.json';
  static const String fileSettings = 'settings.json';
  static const String fileAuth = 'auth.json';
  static const String fileSentences = 'sentences.json';
  static const String fileTenseProgress = 'tense_progress.json';

  static const List<String> allJsonFiles = [
    fileGrammar,
    fileTense,
    fileVerbs,
    fileExamples,
    fileQuiz,
    fileDailyTasks,
    fileAchievements,
    fileUser,
    fileProgress,
    fileRewards,
    fileSettings,
    fileAuth,
    fileSentences,
    fileTenseProgress,
  ];

  /// Security notice regarding offline credentials
  static const String offlineSecurityNotice =
      'Security Notice: EasyLearning is a 100% offline educational application. '
      'Authentication is verified locally using salted cryptographic hashes (PBKDF2-SHA256). '
      'Offline credentials are not server-guarded and can theoretically be accessed by anyone '
      'with physical access to the device file system or decompiled app package. '
      'Do not use sensitive personal passwords.';
}

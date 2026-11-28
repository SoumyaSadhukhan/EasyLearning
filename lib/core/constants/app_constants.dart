import 'package:flutter/material.dart';

/// Application constants, theme colors, reward point values, and achievement rules.
class AppConstants {
  // Reward Points Specification
  static const int pointsLessonCompletion = 10;
  static const int pointsCorrectQuizAnswer = 5;
  static const int pointsDailyTaskCompletion = 20;
  static const int pointsDailyCompletionBonus = 30;
  static const int pointsTopicCompletion = 50;
  static const int pointsSevenDayStreak = 100;

  // Level thresholds (cumulative points)
  static const int level1MinPoints = 0;      // Beginner
  static const int level2MinPoints = 100;    // Word Explorer
  static const int level3MinPoints = 300;    // Tense Detective
  static const int level4MinPoints = 600;    // Sentence Builder
  static const int level5MinPoints = 1000;   // Grammar Champion
  static const int level6MinPoints = 1500;   // Master of English

  static String getLevelName(int level) {
    switch (level) {
      case 1:
        return 'Grammar Beginner';
      case 2:
        return 'Word Explorer';
      case 3:
        return 'Tense Detective';
      case 4:
        return 'Sentence Builder';
      case 5:
        return 'Grammar Champion';
      case 6:
      default:
        return 'Master of English';
    }
  }

  static int calculateLevel(int points) {
    if (points >= level6MinPoints) return 6;
    if (points >= level5MinPoints) return 5;
    if (points >= level4MinPoints) return 4;
    if (points >= level3MinPoints) return 3;
    if (points >= level2MinPoints) return 2;
    return 1;
  }

  static double calculateLevelProgress(int points) {
    final level = calculateLevel(points);
    switch (level) {
      case 1:
        return (points - level1MinPoints) / (level2MinPoints - level1MinPoints);
      case 2:
        return (points - level2MinPoints) / (level3MinPoints - level2MinPoints);
      case 3:
        return (points - level3MinPoints) / (level4MinPoints - level3MinPoints);
      case 4:
        return (points - level4MinPoints) / (level5MinPoints - level4MinPoints);
      case 5:
        return (points - level5MinPoints) / (level6MinPoints - level5MinPoints);
      default:
        return 1.0;
    }
  }

  // Child-Friendly Palette
  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color accentPurple = Color(0xFF8E44AD);
  static const Color sunnyYellow = Color(0xFFF5A623);
  static const Color playfulOrange = Color(0xFFFF7043);
  static const Color grassGreen = Color(0xFF2ECC71);
  static const Color berryRed = Color(0xFFE74C3C);
  static const Color bubblegumPink = Color(0xFFFF69B4);
  static const Color softBlushBg = Color(0xFFFFF7FA);
  static const Color rosePink = Color(0xFFFF6B9D);
  static const Color softLavender = Color(0xFF9B6BFF);
  static const Color mintTeal = Color(0xFF2EC4B6);
  static const Color skyBlue = Color(0xFF4EA8DE);
  static const Color softBackground = Color(0xFFFFF7FA);
  static const Color cardSurface = Colors.white;
  static const Color textDark = Color(0xFF2D264B);
  static const Color textMuted = Color(0xFF7B7494);

  // Gradient themes
  static const LinearGradient girlHeroGradient = LinearGradient(
    colors: [Color(0xFFFF6B9D), Color(0xFF9B6BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintSkyGradient = LinearGradient(
    colors: [Color(0xFF2EC4B6), Color(0xFF4EA8DE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF4A90E2), Color(0xFF9B51E0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunnyGradient = LinearGradient(
    colors: [Color(0xFFF39C12), Color(0xFFF1C40F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coralGradient = LinearGradient(
    colors: [Color(0xFFFF5722), Color(0xFFFF8A65)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

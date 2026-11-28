/// Model representing a child user profile in EasyLearning.
class UserModel {
  final String username;
  final String displayName;
  final String avatarId;
  final int level;
  final int totalPoints;
  final int streakDays;
  final String lastActiveDate;
  final String joinedAt;

  const UserModel({
    required this.username,
    required this.displayName,
    required this.avatarId,
    required this.level,
    required this.totalPoints,
    required this.streakDays,
    required this.lastActiveDate,
    required this.joinedAt,
  });

  UserModel copyWith({
    String? username,
    String? displayName,
    String? avatarId,
    int? level,
    int? totalPoints,
    int? streakDays,
    String? lastActiveDate,
    String? joinedAt,
  }) {
    return UserModel(
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarId: avatarId ?? this.avatarId,
      level: level ?? this.level,
      totalPoints: totalPoints ?? this.totalPoints,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'display_name': displayName,
        'avatar_id': avatarId,
        'level': level,
        'total_points': totalPoints,
        'streak_days': streakDays,
        'last_active_date': lastActiveDate,
        'joined_at': joinedAt,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        username: json['username'] as String? ?? 'student',
        displayName: json['display_name'] as String? ?? 'Young Learner',
        avatarId: json['avatar_id'] as String? ?? 'avatar_owl',
        level: json['level'] as int? ?? 1,
        totalPoints: json['total_points'] as int? ?? 0,
        streakDays: json['streak_days'] as int? ?? 1,
        lastActiveDate: json['last_active_date'] as String? ?? '',
        joinedAt: json['joined_at'] as String? ?? '',
      );
}

/// Model representing authentication state in auth.json.
class AuthModel {
  final String username;
  final String passwordHash;
  final String salt;
  final int iterations;
  final bool isLoggedIn;
  final String? lastLoginAt;

  const AuthModel({
    required this.username,
    required this.passwordHash,
    required this.salt,
    required this.iterations,
    required this.isLoggedIn,
    this.lastLoginAt,
  });

  AuthModel copyWith({
    String? username,
    String? passwordHash,
    String? salt,
    int? iterations,
    bool? isLoggedIn,
    String? lastLoginAt,
  }) {
    return AuthModel(
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      iterations: iterations ?? this.iterations,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'password_hash': passwordHash,
        'salt': salt,
        'iterations': iterations,
        'is_logged_in': isLoggedIn,
        'last_login_at': lastLoginAt,
      };

  factory AuthModel.fromJson(Map<String, dynamic> json) => AuthModel(
        username: json['username'] as String? ?? 'student',
        passwordHash: json['password_hash'] as String? ?? '',
        salt: json['salt'] as String? ?? '',
        iterations: json['iterations'] as int? ?? 10000,
        isLoggedIn: json['is_logged_in'] as bool? ?? false,
        lastLoginAt: json['last_login_at'] as String?,
      );
}

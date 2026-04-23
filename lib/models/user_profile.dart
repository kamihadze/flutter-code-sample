class UserProfile {
  final String id;
  final String displayName;
  final String email;
  final String? avatarUrl;
  final DailyGoals goals;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.goals,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatar_url'] as String?,
      goals: DailyGoals.fromJson(
        (json['goals'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
    );
  }
}

class DailyGoals {
  final int steps;
  final int waterMl;
  final int sleepMinutes;

  const DailyGoals({
    this.steps = 10000,
    this.waterMl = 2000,
    this.sleepMinutes = 480,
  });

  factory DailyGoals.fromJson(Map<String, dynamic> json) {
    return DailyGoals(
      steps: (json['steps'] as num?)?.toInt() ?? 10000,
      waterMl: (json['water_ml'] as num?)?.toInt() ?? 2000,
      sleepMinutes: (json['sleep_minutes'] as num?)?.toInt() ?? 480,
    );
  }
}

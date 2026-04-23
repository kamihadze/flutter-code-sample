enum ActivityType { steps, water, sleep, workout }

extension ActivityTypeLabel on ActivityType {
  String get label {
    switch (this) {
      case ActivityType.steps:
        return 'Steps';
      case ActivityType.water:
        return 'Water';
      case ActivityType.sleep:
        return 'Sleep';
      case ActivityType.workout:
        return 'Workout';
    }
  }

  String get unit {
    switch (this) {
      case ActivityType.steps:
        return 'steps';
      case ActivityType.water:
        return 'ml';
      case ActivityType.sleep:
        return 'min';
      case ActivityType.workout:
        return 'min';
    }
  }
}

class Activity {
  final String id;
  final ActivityType type;
  final double value;
  final DateTime recordedAt;
  final String? note;

  const Activity({
    required this.id,
    required this.type,
    required this.value,
    required this.recordedAt,
    this.note,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      type: _parseType(json['type'] as String),
      value: (json['value'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'value': value,
        'recorded_at': recordedAt.toIso8601String(),
        if (note != null) 'note': note,
      };

  Activity copyWith({
    String? id,
    ActivityType? type,
    double? value,
    DateTime? recordedAt,
    String? note,
  }) =>
      Activity(
        id: id ?? this.id,
        type: type ?? this.type,
        value: value ?? this.value,
        recordedAt: recordedAt ?? this.recordedAt,
        note: note ?? this.note,
      );

  static ActivityType _parseType(String raw) {
    return ActivityType.values.firstWhere(
      (ActivityType t) => t.name == raw,
      orElse: () => ActivityType.steps,
    );
  }
}

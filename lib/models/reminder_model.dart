// lib/models/reminder_model.dart

enum ReminderType { medicine, exercise, water, checkup, sleep }

class ReminderModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final ReminderType type;
  final TimeOfDayModel time;
  final List<int> days; // 1=Mon ... 7=Sun
  final bool isActive;
  final DateTime createdAt;

  ReminderModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.type,
    required this.time,
    required this.days,
    this.isActive = true,
    required this.createdAt,
  });

  factory ReminderModel.fromMap(Map<String, dynamic> map, String id) {
    return ReminderModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'],
      type: ReminderType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ReminderType.medicine,
      ),
      time: TimeOfDayModel(
        hour: map['timeHour'] ?? 8,
        minute: map['timeMinute'] ?? 0,
      ),
      days: List<int>.from(map['days'] ?? [1, 2, 3, 4, 5, 6, 7]),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'type': type.name,
      'timeHour': time.hour,
      'timeMinute': time.minute,
      'days': days,
      'isActive': isActive,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  String get typeEmoji {
    switch (type) {
      case ReminderType.medicine:  return '💊';
      case ReminderType.exercise:  return '🏃';
      case ReminderType.water:     return '💧';
      case ReminderType.checkup:   return '🩺';
      case ReminderType.sleep:     return '😴';
    }
  }

  String get typeLabel {
    switch (type) {
      case ReminderType.medicine:  return 'Obat';
      case ReminderType.exercise:  return 'Olahraga';
      case ReminderType.water:     return 'Minum Air';
      case ReminderType.checkup:   return 'Checkup';
      case ReminderType.sleep:     return 'Tidur';
    }
  }

  ReminderModel copyWith({bool? isActive}) {
    return ReminderModel(
      id: id,
      userId: userId,
      title: title,
      description: description,
      type: type,
      time: time,
      days: days,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}

class TimeOfDayModel {
  final int hour;
  final int minute;

  TimeOfDayModel({required this.hour, required this.minute});

  String get formatted {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

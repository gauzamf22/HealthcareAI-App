// lib/models/health_record.dart

class HealthRecord {
  final String id;
  final String userId;
  final double? weight;       // kg
  final double? bloodSugar;   // mg/dL
  final int? systolic;        // mmHg
  final int? diastolic;       // mmHg
  final int? heartRate;       // bpm
  final int? steps;
  final double? sleepHours;
  final int? calories;
  final String? notes;
  final DateTime recordedAt;

  HealthRecord({
    required this.id,
    required this.userId,
    this.weight,
    this.bloodSugar,
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.steps,
    this.sleepHours,
    this.calories,
    this.notes,
    required this.recordedAt,
  });

  factory HealthRecord.fromMap(Map<String, dynamic> map, String id) {
    return HealthRecord(
      id: id,
      userId: map['userId'] ?? '',
      weight: (map['weight'] as num?)?.toDouble(),
      bloodSugar: (map['bloodSugar'] as num?)?.toDouble(),
      systolic: map['systolic'],
      diastolic: map['diastolic'],
      heartRate: map['heartRate'],
      steps: map['steps'],
      sleepHours: (map['sleepHours'] as num?)?.toDouble(),
      calories: map['calories'],
      notes: map['notes'],
      recordedAt: DateTime.fromMillisecondsSinceEpoch(map['recordedAt'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'weight': weight,
      'bloodSugar': bloodSugar,
      'systolic': systolic,
      'diastolic': diastolic,
      'heartRate': heartRate,
      'steps': steps,
      'sleepHours': sleepHours,
      'calories': calories,
      'notes': notes,
      'recordedAt': recordedAt.millisecondsSinceEpoch,
    };
  }
}

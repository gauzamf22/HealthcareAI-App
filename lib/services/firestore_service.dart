// lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/health_record.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _uuid = Uuid();

  // ─── Health Records ──────────────────────────────────────────────────────────

  Future<void> addHealthRecord(HealthRecord record) async {
    await _db
        .collection('users')
        .doc(record.userId)
        .collection('health_records')
        .doc(record.id)
        .set(record.toMap());
  }

  Stream<List<HealthRecord>> watchHealthRecords(String userId, {int limit = 30}) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('health_records')
        .orderBy('recordedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => HealthRecord.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<HealthRecord>> getHealthRecords(String userId, {int limit = 30}) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('health_records')
        .orderBy('recordedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((doc) => HealthRecord.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> deleteHealthRecord(String userId, String recordId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('health_records')
        .doc(recordId)
        .delete();
  }

  // ─── Reminders ───────────────────────────────────────────────────────────────

  Stream<List<ReminderModel>> watchReminders(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ReminderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await _db
        .collection('users')
        .doc(reminder.userId)
        .collection('reminders')
        .doc(reminder.id)
        .set(reminder.toMap());
  }

  Future<void> toggleReminder(String userId, String reminderId, bool isActive) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .doc(reminderId)
        .update({'isActive': isActive});
  }

  Future<void> deleteReminder(String userId, String reminderId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('reminders')
        .doc(reminderId)
        .delete();
  }

  // ─── User Profile ─────────────────────────────────────────────────────────

  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  // ─── Helper ─────────────────────────────────────────────────────────────────

  String generateId() => _uuid.v4();
}

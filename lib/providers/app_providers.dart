// lib/providers/app_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/health_record.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final userProfileProvider = FutureProvider.family<UserModel?, String>((ref, uid) async {
  return ref.watch(authServiceProvider).getUserProfile(uid);
});

// ── Firestore ─────────────────────────────────────────────────────────────────

final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

final healthRecordsProvider = StreamProvider.family<List<HealthRecord>, String>((ref, userId) {
  return ref.watch(firestoreServiceProvider).watchHealthRecords(userId);
});

final remindersProvider = StreamProvider.family<List<ReminderModel>, String>((ref, userId) {
  return ref.watch(firestoreServiceProvider).watchReminders(userId);
});
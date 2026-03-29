// lib/screens/reminder/reminder_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/reminder_model.dart';
import '../../providers/app_providers.dart';
import '../../services/notification_service.dart';
import '../../widgets/custom_button.dart';

class ReminderScreen extends ConsumerWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox();

    final remindersAsync = ref.watch(remindersProvider(user.uid));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Reminder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
            onPressed: () => _showAddSheet(context, user.uid),
          ),
          const Gap(8),
        ],
      ),
      body: remindersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (reminders) {
          if (reminders.isEmpty) {
            return _EmptyState(onAdd: () => _showAddSheet(context, user.uid));
          }

          final active   = reminders.where((r) => r.isActive).toList();
          final inactive = reminders.where((r) => !r.isActive).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (active.isNotEmpty) ...[
                _SectionHeader('Aktif', active.length),
                const Gap(12),
                ...active.asMap().entries.map((e) => _ReminderCard(
                  reminder: e.value,
                  userId: user.uid,
                  delay: e.key * 60,
                )),
                const Gap(20),
              ],
              if (inactive.isNotEmpty) ...[
                _SectionHeader('Nonaktif', inactive.length),
                const Gap(12),
                ...inactive.asMap().entries.map((e) => _ReminderCard(
                  reminder: e.value,
                  userId: user.uid,
                  delay: e.key * 60,
                )),
              ],
              const Gap(100),
            ],
          );
        },
      ),
    );
  }

  void _showAddSheet(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddReminderSheet(userId: userId),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader(this.title, this.count);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        const Gap(8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(8)),
          child: Text('$count', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
      ],
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  final ReminderModel reminder;
  final String userId;
  final int delay;

  const _ReminderCard({required this.reminder, required this.userId, required this.delay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dayNames = ['', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Dismissible(
      key: Key(reminder.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
      onDismissed: (_) {
        ref.read(firestoreServiceProvider).deleteReminder(userId, reminder.id);
        NotificationService().cancelReminder(reminder.id.hashCode);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: reminder.isActive ? AppColors.primary.withOpacity(0.25) : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Emoji + glow
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: (reminder.isActive ? AppColors.primary : AppColors.textMuted).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(reminder.typeEmoji, style: const TextStyle(fontSize: 22))),
            ),
            const Gap(14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reminder.title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
                  const Gap(2),
                  Text(reminder.typeLabel, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const Gap(6),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: AppColors.textMuted, size: 13),
                      const Gap(4),
                      Text(reminder.time.formatted, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      const Gap(12),
                      Expanded(
                        child: Wrap(
                          spacing: 4,
                          children: reminder.days.map((d) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(dayNames[d], style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.w600)),
                          )).toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Toggle
            Switch.adaptive(
              value: reminder.isActive,
              activeColor: AppColors.primary,
              inactiveTrackColor: AppColors.bgSurface,
              onChanged: (val) {
                ref.read(firestoreServiceProvider).toggleReminder(userId, reminder.id, val);
                if (val) {
                  NotificationService().scheduleReminder(reminder.copyWith(isActive: val));
                } else {
                  NotificationService().cancelReminder(reminder.id.hashCode);
                }
              },
            ),
          ],
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.05),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⏰', style: TextStyle(fontSize: 64)).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 0.9, end: 1.1, duration: 1500.ms),
          const Gap(20),
          const Text('Belum ada reminder', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
          const Gap(8),
          const Text('Tambahkan pengingat untuk minum obat\natau waktu olahraga Anda', style: TextStyle(color: AppColors.textSecondary, fontSize: 13), textAlign: TextAlign.center),
          const Gap(28),
          SizedBox(
            width: 200,
            child: GradientButton(label: 'Tambah Reminder', onPressed: onAdd),
          ),
        ],
      ),
    );
  }
}

// ─── Add Reminder Sheet ───────────────────────────────────────────────────────

class _AddReminderSheet extends ConsumerStatefulWidget {
  final String userId;
  const _AddReminderSheet({required this.userId});

  @override
  ConsumerState<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends ConsumerState<_AddReminderSheet> {
  final _titleCtrl   = TextEditingController();
  ReminderType _type = ReminderType.medicine;
  TimeOfDay _time    = const TimeOfDay(hour: 8, minute: 0);
  List<int> _days    = [1, 2, 3, 4, 5, 6, 7];
  bool _loading      = false;

  @override
  void dispose() { _titleCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (_titleCtrl.text.isEmpty || _days.isEmpty) return;
    setState(() => _loading = true);

    final reminder = ReminderModel(
      id:        const Uuid().v4(),
      userId:    widget.userId,
      title:     _titleCtrl.text.trim(),
      type:      _type,
      time:      TimeOfDayModel(hour: _time.hour, minute: _time.minute),
      days:      _days,
      createdAt: DateTime.now(),
    );

    await ref.read(firestoreServiceProvider).addReminder(reminder);
    await NotificationService().scheduleReminder(reminder);

    if (mounted) Navigator.pop(context);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const Gap(20),
            const Text('Tambah Reminder', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const Gap(24),

            // Title
            const Text('Judul Reminder', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const Gap(8),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(hintText: 'cth: Minum Metformin'),
            ),
            const Gap(20),

            // Type
            const Text('Jenis', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const Gap(10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReminderType.values.map((t) {
                final dummy = ReminderModel(id: '', userId: '', title: '', type: t, time: TimeOfDayModel(hour: 0, minute: 0), days: [], createdAt: DateTime.now());
                final selected = _type == t;
                return GestureDetector(
                  onTap: () => setState(() => _type = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.glowOrange : AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(
                      '${dummy.typeEmoji} ${dummy.typeLabel}',
                      style: TextStyle(
                        color: selected ? AppColors.primary : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const Gap(20),

            // Time
            const Text('Waktu', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const Gap(10),
            GestureDetector(
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: _time);
                if (picked != null) setState(() => _time = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 20),
                    const Gap(12),
                    Text(
                      '${_time.hour.toString().padLeft(2,'0')}:${_time.minute.toString().padLeft(2,'0')}',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),

            const Gap(20),

            // Days
            const Text('Hari', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const Gap(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final day = i + 1;
                final sel = _days.contains(day);
                return GestureDetector(
                  onTap: () => setState(() => sel ? _days.remove(day) : _days.add(day)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.bgSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                    ),
                    child: Center(
                      child: Text(
                        dayNames[i],
                        style: TextStyle(
                          color: sel ? Colors.black : AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            const Gap(28),
            GradientButton(label: 'Simpan Reminder', loading: _loading, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

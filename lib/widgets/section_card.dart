// lib/widgets/section_card.dart

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../core/constants/app_colors.dart';

class SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;
  final Widget child;
  final VoidCallback? onTap;

  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const Gap(8),
              Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
              if (subtitle != null) ...[
                const Spacer(),
                Text(subtitle!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ],
          ),
          const Gap(16),
          child,
        ],
      ),
    );
  }
}

// lib/widgets/health_card.dart — merged below

class HealthRecordTile extends StatelessWidget {
  final dynamic record; // HealthRecord

  const HealthRecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final metrics = <_Metric>[];
    if (record.weight != null)     metrics.add(_Metric('⚖️', '${record.weight!.toStringAsFixed(1)} kg'));
    if (record.bloodSugar != null) metrics.add(_Metric('🩸', '${record.bloodSugar!.toInt()} mg/dL'));
    if (record.systolic != null)   metrics.add(_Metric('❤️', '${record.systolic}/${record.diastolic}'));
    if (record.heartRate != null)  metrics.add(_Metric('💓', '${record.heartRate} bpm'));
    if (record.steps != null)      metrics.add(_Metric('🚶', '${record.steps} steps'));

    final dt = record.recordedAt as DateTime;
    final dateStr = '${dt.day}/${dt.month}/${dt.year}';
    final timeStr = '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textMuted),
              const Gap(5),
              Text('$dateStr  $timeStr', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ],
          ),
          const Gap(10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: metrics.map((m) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Text('${m.emoji} ${m.value}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _Metric {
  final String emoji, value;
  _Metric(this.emoji, this.value);
}

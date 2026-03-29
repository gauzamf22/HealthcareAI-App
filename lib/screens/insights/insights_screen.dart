// lib/screens/insights/insights_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/health_insights.dart';
import '../../providers/app_providers.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const SizedBox();

    final recordsAsync = ref.watch(healthRecordsProvider(user.uid));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(title: const Text('AI Health Insight')),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (records) {
          final insights = HealthInsights.generate(records.reversed.toList());
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildAIBanner().animate().fadeIn(duration: 500.ms),
              const Gap(24),

              if (records.isNotEmpty) ...[
                _buildSummaryRow(records).animate().fadeIn(delay: 100.ms),
                const Gap(24),
              ],

              Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                  ),
                  const Gap(8),
                  const Text(
                    'Rekomendasi Untukmu',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ).animate().fadeIn(delay: 150.ms),
              const Gap(16),

              ...insights.asMap().entries.map((e) => _InsightCard(
                    item: e.value,
                    delay: 200 + e.key * 80,
                  )),

              const Gap(24),
              _buildTipsSection().animate().fadeIn(delay: 500.ms),
              const Gap(100),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAIBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1208), Color(0xFF0D0D1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.borderGlow),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 24, spreadRadius: 2),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: AppColors.primaryGradient,
            ),
            child: const Icon(Icons.psychology_rounded, color: Colors.black, size: 28),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.95, end: 1.05, duration: 2000.ms, curve: Curves.easeInOut),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
                      child: const Text(
                        'HealthTrack AI',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Gap(8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.glowOrange,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                      ),
                      child: const Text(
                        'BETA',
                        style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const Gap(4),
                const Text(
                  'Analisis cerdas berdasarkan data kesehatanmu',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(records) {
    final latest = records.isNotEmpty ? records.first : null;
    return Row(
      children: [
        // Fix: ganti Icons.database_rounded → Icons.storage_rounded
        _MiniStat('Rekaman', '${records.length}', Icons.storage_rounded, AppColors.primary),
        const Gap(10),
        _MiniStat(
          'Berat',
          latest?.weight != null ? '${latest!.weight!.toStringAsFixed(0)} kg' : '—',
          Icons.monitor_weight_outlined,
          AppColors.info,
        ),
        const Gap(10),
        _MiniStat(
          'Gula',
          latest?.bloodSugar != null ? '${latest!.bloodSugar!.toInt()}' : '—',
          Icons.water_drop_outlined,
          AppColors.danger,
        ),
      ],
    );
  }

  Widget _buildTipsSection() {
    const tips = [
      ('🚶', 'Olahraga Rutin', '30 menit aktivitas fisik sedang per hari menurunkan risiko penyakit kronis hingga 35%.'),
      ('🥗', 'Pola Makan Sehat', 'Konsumsi 5 porsi buah dan sayuran setiap hari untuk mendapatkan vitamin dan mineral optimal.'),
      ('💧', 'Hidrasi Optimal', 'Minum 8 gelas air per hari membantu fungsi ginjal, konsentrasi, dan metabolisme tubuh.'),
      ('🧘', 'Kelola Stres', 'Stres kronis meningkatkan kortisol yang berdampak pada tekanan darah dan imunitas tubuh.'),
      ('😴', 'Tidur Berkualitas', 'Tidur 7–9 jam memulihkan sel tubuh, menstabilkan hormon, dan menjaga kesehatan jantung.'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.tips_and_updates_rounded, color: AppColors.primary, size: 18),
            Gap(8),
            Text(
              'Tips Kesehatan Umum',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const Gap(14),
        ...tips.map((t) => _TipRow(emoji: t.$1, title: t.$2, desc: t.$3)),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final InsightItem item;
  final int delay;

  const _InsightCard({required this.item, required this.delay});

  Color get _color {
    switch (item.type) {
      case InsightType.success: return AppColors.success;
      case InsightType.warning: return AppColors.primary;
      case InsightType.danger:  return AppColors.danger;
      case InsightType.info:    return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _color.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: _color.withOpacity(0.05), blurRadius: 16)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(item.icon, style: const TextStyle(fontSize: 20))),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: TextStyle(color: _color, fontWeight: FontWeight.w600, fontSize: 14)),
                const Gap(4),
                Text(item.message, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: 0.05);
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _MiniStat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const Gap(6),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16)),
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final String emoji, title, desc;
  const _TipRow({required this.emoji, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                const Gap(3),
                Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
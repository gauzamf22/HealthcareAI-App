// lib/screens/dashboard/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../models/health_record.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/section_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
      data: (user) {
        if (user == null) return const SizedBox();
        final recordsAsync = ref.watch(healthRecordsProvider(user.uid));
        return _DashboardContent(
          userId: user.uid,
          userName: user.displayName ?? 'Pengguna',
          recordsAsync: recordsAsync,
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final String userId;
  final String userName;
  final AsyncValue<List<HealthRecord>> recordsAsync;

  const _DashboardContent({
    required this.userId,
    required this.userName,
    required this.recordsAsync,
  });

  @override
  Widget build(BuildContext context) {
    final latest = recordsAsync.valueOrNull?.firstOrNull;
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Selamat Pagi'
        : now.hour < 17
            ? 'Selamat Siang'
            : 'Selamat Malam';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            backgroundColor: AppColors.bgDark,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: AppColors.primaryGradient,
                  ),
                  child: const Icon(Icons.favorite_rounded, color: Colors.black, size: 18),
                ),
                const Gap(10),
                ShaderMask(
                  shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
                  child: const Text(
                    'HealthTrack',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.notifications_outlined, size: 20),
                ),
                onPressed: () {},
              ),
              const Gap(8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Gap(8),

                // Greeting
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$greeting,',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          ),
                          Text(
                            userName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStreakBadge(),
                  ],
                ).animate().fadeIn().slideY(begin: -0.1),

                const Gap(20),

                // Hero Card
                _buildHeroCard(latest).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                const Gap(24),

                // Stats
                _sectionHeader('Statistik Hari Ini', Icons.bar_chart_rounded),
                const Gap(14),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(
                      icon: Icons.directions_walk_rounded,
                      label: 'Langkah',
                      value: latest?.steps?.toString() ?? '—',
                      unit: 'steps',
                      color: AppColors.primary,
                      progress: latest != null ? (latest.steps ?? 0) / 10000 : 0,
                      target: '10.000',
                    ),
                    StatCard(
                      icon: Icons.favorite_rounded,
                      label: 'Detak Jantung',
                      value: latest?.heartRate?.toString() ?? '—',
                      unit: 'bpm',
                      color: AppColors.danger,
                      progress: latest != null ? ((latest.heartRate ?? 70) - 40) / 120 : 0,
                      target: '60–100',
                    ),
                    StatCard(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Kalori',
                      value: latest?.calories?.toString() ?? '—',
                      unit: 'kcal',
                      color: AppColors.info,
                      progress: latest != null ? (latest.calories ?? 0) / 2000 : 0,
                      target: '2.000',
                    ),
                    StatCard(
                      icon: Icons.bedtime_rounded,
                      label: 'Tidur',
                      value: latest?.sleepHours?.toStringAsFixed(1) ?? '—',
                      unit: 'jam',
                      color: AppColors.success,
                      progress: latest != null ? (latest.sleepHours ?? 0) / 9 : 0,
                      target: '7–9 jam',
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms),

                const Gap(24),

                // Recent records
                _sectionHeader('Riwayat Terbaru', Icons.history_rounded),
                const Gap(14),

                recordsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text(
                    'Gagal memuat data',
                    style: TextStyle(color: AppColors.danger),
                  ),
                  data: (records) {
                    if (records.isEmpty) return _buildEmptyState();
                    return Column(
                      children: records
                          .take(5)
                          .toList()
                          .asMap()
                          .entries
                          .map((e) => HealthRecordTile(record: e.value)
                              .animate()
                              .fadeIn(delay: Duration(milliseconds: 300 + e.key * 80))
                              .slideX(begin: 0.1))
                          .toList(),
                    );
                  },
                ),

                const Gap(100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(HealthRecord? latest) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1208), Color(0xFF120D1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.borderGlow),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.glowOrange,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Gap(6),
                    const Text(
                      'Live',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('dd MMM yyyy').format(DateTime.now()),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          const Gap(20),
          Row(
            children: [
              _vitalItem(
                'Berat',
                latest?.weight != null
                    ? '${latest!.weight!.toStringAsFixed(1)} kg'
                    : '—',
                AppColors.primary,
              ),
              _divider(),
              _vitalItem(
                'Gula Darah',
                latest?.bloodSugar != null
                    ? '${latest!.bloodSugar!.toInt()} mg/dL'
                    : '—',
                AppColors.danger,
              ),
              _divider(),
              _vitalItem(
                'Tekanan',
                latest?.systolic != null
                    ? '${latest!.systolic}/${latest.diastolic}'
                    : '—',
                AppColors.info,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vitalItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(4),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: AppColors.border);

  Widget _buildStreakBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.glowOrange,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGlow),
      ),
      child: const Row(
        children: [
          Text('🔥', style: TextStyle(fontSize: 16)),
          Gap(6),
          Text(
            '7 hari',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const Gap(8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Text('📊', style: TextStyle(fontSize: 40)),
          Gap(12),
          Text(
            'Belum ada data',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          ),
          Gap(4),
          Text(
            'Tambah data kesehatan pertama Anda di tab Tracking',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
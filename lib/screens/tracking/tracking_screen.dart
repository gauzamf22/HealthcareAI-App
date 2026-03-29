// lib/screens/tracking/tracking_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../models/health_record.dart';
import '../../providers/app_providers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.valueOrNull;
    if (user == null) return const SizedBox();

    final recordsAsync = ref.watch(healthRecordsProvider(user.uid));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('Tracking Kesehatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
            onPressed: () => _showAddRecordSheet(context, user.uid),
          ),
          const Gap(8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.black,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Berat Badan'),
                Tab(text: 'Gula Darah'),
                Tab(text: 'Tekanan'),
              ],
            ),
          ),
        ),
      ),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.danger))),
        data: (records) => TabBarView(
          controller: _tabCtrl,
          children: [
            _WeightTab(records: records, userId: user.uid),
            _BloodSugarTab(records: records, userId: user.uid),
            _BloodPressureTab(records: records, userId: user.uid),
          ],
        ),
      ),
    );
  }

  void _showAddRecordSheet(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddRecordSheet(userId: userId),
    );
  }
}

// ─── Weight Tab ───────────────────────────────────────────────────────────────

class _WeightTab extends ConsumerWidget {
  final List<HealthRecord> records;
  final String userId;

  const _WeightTab({required this.records, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weightData = records.where((r) => r.weight != null).toList().reversed.take(14).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Chart
        SectionCard(
          title: 'Tren Berat Badan',
          subtitle: '14 hari terakhir',
          icon: Icons.show_chart_rounded,
          iconColor: AppColors.primary,
          child: weightData.isEmpty
              ? _emptyChart()
              : SizedBox(
                  height: 180,
                  child: LineChart(_buildLineChartData(
                    weightData.map((r) => r.weight!).toList(),
                    AppColors.primary,
                  )),
                ),
        ).animate().fadeIn(delay: 100.ms),

        const Gap(16),

        // Latest reading
        if (weightData.isNotEmpty) ...[
          _CurrentReading(
            label: 'Berat Terkini',
            value: '${weightData.last.weight!.toStringAsFixed(1)} kg',
            subtitle: 'BMI: ${_calcBMI(weightData.last.weight!)}',
            color: AppColors.primary,
            icon: '⚖️',
          ).animate().fadeIn(delay: 150.ms),
          const Gap(16),
        ],

        // Records list
        SectionCard(
          title: 'Riwayat',
          icon: Icons.history_rounded,
          iconColor: AppColors.textSecondary,
          child: Column(
            children: weightData.reversed.take(7).toList().asMap().entries.map((e) {
              return _RecordRow(
                label: '${e.value.weight!.toStringAsFixed(1)} kg',
                date: e.value.recordedAt,
                color: AppColors.primary,
                icon: '⚖️',
                index: e.key,
                userId: userId,
                recordId: e.value.id,
                ref: ref,
              );
            }).toList(),
          ),
        ).animate().fadeIn(delay: 200.ms),
      ],
    );
  }

  String _calcBMI(double weight) {
    const height = 170.0; // default height cm
    final bmi = weight / ((height / 100) * (height / 100));
    String label;
    if (bmi < 18.5) label = 'Kurus';
    else if (bmi < 25) label = 'Normal';
    else if (bmi < 30) label = 'Gemuk';
    else label = 'Obesitas';
    return '${bmi.toStringAsFixed(1)} ($label)';
  }

  Widget _emptyChart() => const SizedBox(
    height: 120,
    child: Center(child: Text('Belum ada data. Tambah rekaman pertama!', style: TextStyle(color: AppColors.textMuted), textAlign: TextAlign.center)),
  );
}

// ─── Blood Sugar Tab ──────────────────────────────────────────────────────────

class _BloodSugarTab extends ConsumerWidget {
  final List<HealthRecord> records;
  final String userId;

  const _BloodSugarTab({required this.records, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = records.where((r) => r.bloodSugar != null).toList().reversed.take(14).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SectionCard(
          title: 'Tren Gula Darah',
          subtitle: '14 hari terakhir',
          icon: Icons.show_chart_rounded,
          iconColor: AppColors.danger,
          child: data.isEmpty
              ? const SizedBox(height: 120, child: Center(child: Text('Belum ada data', style: TextStyle(color: AppColors.textMuted))))
              : SizedBox(
                  height: 180,
                  child: LineChart(_buildLineChartData(
                    data.map((r) => r.bloodSugar!).toList(),
                    AppColors.danger,
                  )),
                ),
        ).animate().fadeIn(delay: 100.ms),

        const Gap(16),

        if (data.isNotEmpty) ...[
          _CurrentReading(
            label: 'Gula Darah Terkini',
            value: '${data.last.bloodSugar!.toInt()} mg/dL',
            subtitle: _bsStatus(data.last.bloodSugar!),
            color: AppColors.danger,
            icon: '🩸',
          ).animate().fadeIn(delay: 150.ms),
          const Gap(16),
        ],

        // Reference ranges
        SectionCard(
          title: 'Rentang Normal',
          icon: Icons.info_outline_rounded,
          iconColor: AppColors.info,
          child: Column(
            children: [
              _RangeRow('Puasa', '70 – 100 mg/dL', AppColors.success),
              _RangeRow('2 jam setelah makan', '< 140 mg/dL', AppColors.primary),
              _RangeRow('Pradiabetes', '100 – 125 mg/dL', AppColors.primary),
              _RangeRow('Diabetes', '≥ 126 mg/dL', AppColors.danger),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms),

        const Gap(16),

        SectionCard(
          title: 'Riwayat',
          icon: Icons.history_rounded,
          iconColor: AppColors.textSecondary,
          child: Column(
            children: data.reversed.take(7).toList().asMap().entries.map((e) {
              return _RecordRow(
                label: '${e.value.bloodSugar!.toInt()} mg/dL',
                date: e.value.recordedAt,
                color: AppColors.danger,
                icon: '🩸',
                index: e.key,
                userId: userId,
                recordId: e.value.id,
                ref: ref,
              );
            }).toList(),
          ),
        ).animate().fadeIn(delay: 250.ms),
      ],
    );
  }

  String _bsStatus(double bs) {
    if (bs < 70) return '⚠️ Rendah (Hipoglikemia)';
    if (bs <= 100) return '✅ Normal';
    if (bs <= 125) return '⚠️ Pradiabetes';
    return '🚨 Tinggi (Diabetes)';
  }
}

// ─── Blood Pressure Tab ───────────────────────────────────────────────────────

class _BloodPressureTab extends ConsumerWidget {
  final List<HealthRecord> records;
  final String userId;

  const _BloodPressureTab({required this.records, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = records.where((r) => r.systolic != null).toList().reversed.take(14).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SectionCard(
          title: 'Tekanan Darah (Sistolik)',
          subtitle: '14 hari terakhir',
          icon: Icons.show_chart_rounded,
          iconColor: AppColors.info,
          child: data.isEmpty
              ? const SizedBox(height: 120, child: Center(child: Text('Belum ada data', style: TextStyle(color: AppColors.textMuted))))
              : SizedBox(
                  height: 180,
                  child: LineChart(_buildLineChartData(
                    data.map((r) => r.systolic!.toDouble()).toList(),
                    AppColors.info,
                  )),
                ),
        ).animate().fadeIn(delay: 100.ms),

        const Gap(16),

        if (data.isNotEmpty) ...[
          _CurrentReading(
            label: 'Tekanan Terkini',
            value: '${data.last.systolic}/${data.last.diastolic} mmHg',
            subtitle: _bpStatus(data.last.systolic!, data.last.diastolic!),
            color: AppColors.info,
            icon: '❤️',
          ).animate().fadeIn(delay: 150.ms),
          const Gap(16),
        ],

        SectionCard(
          title: 'Riwayat',
          icon: Icons.history_rounded,
          iconColor: AppColors.textSecondary,
          child: Column(
            children: data.reversed.take(7).toList().asMap().entries.map((e) {
              return _RecordRow(
                label: '${e.value.systolic}/${e.value.diastolic} mmHg',
                date: e.value.recordedAt,
                color: AppColors.info,
                icon: '❤️',
                index: e.key,
                userId: userId,
                recordId: e.value.id,
                ref: ref,
              );
            }).toList(),
          ),
        ).animate().fadeIn(delay: 200.ms),
      ],
    );
  }

  String _bpStatus(int sys, int dia) {
    if (sys < 90 || dia < 60) return '⚠️ Rendah (Hipotensi)';
    if (sys <= 120 && dia <= 80) return '✅ Normal';
    if (sys <= 130 && dia <= 80) return '⚠️ Tinggi Normal';
    if (sys <= 140 || dia <= 90) return '⚠️ Hipertensi Tahap 1';
    return '🚨 Hipertensi Tahap 2';
  }
}

// ─── Shared Chart Builder ────────────────────────────────────────────────────

LineChartData _buildLineChartData(List<double> values, Color color) {
  final spots = values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();
  final minY = values.reduce((a, b) => a < b ? a : b) * 0.95;
  final maxY = values.reduce((a, b) => a > b ? a : b) * 1.05;

  return LineChartData(
    gridData: FlGridData(
      show: true,
      getDrawingHorizontalLine: (v) => FlLine(color: AppColors.border, strokeWidth: 1),
      getDrawingVerticalLine: (v) => FlLine(color: Colors.transparent),
    ),
    titlesData: FlTitlesData(
      leftTitles: AxisTitles(sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
      )),
      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    ),
    borderData: FlBorderData(show: false),
    minY: minY,
    maxY: maxY,
    lineBarsData: [
      LineChartBarData(
        spots: spots,
        isCurved: true,
        curveSmoothness: 0.35,
        color: color,
        barWidth: 2.5,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (s, p, b, i) => FlDotCirclePainter(
            radius: 3,
            color: color,
            strokeWidth: 1.5,
            strokeColor: AppColors.bgDark,
          ),
        ),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [color.withOpacity(0.25), color.withOpacity(0.0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    ],
  );
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────

class _CurrentReading extends StatelessWidget {
  final String label, value, subtitle, icon;
  final Color color;

  const _CurrentReading({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 20)],
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const Gap(2),
                Text(value, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  final String label, icon, recordId, userId;
  final DateTime date;
  final Color color;
  final int index;
  final WidgetRef ref;

  const _RecordRow({
    required this.label,
    required this.date,
    required this.color,
    required this.icon,
    required this.index,
    required this.userId,
    required this.recordId,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(recordId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
      onDismissed: (_) {
        ref.read(firestoreServiceProvider).deleteHealthRecord(userId, recordId);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Text(icon, style: const TextStyle(fontSize: 16))),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 15)),
                  Text(
                    '${date.day}/${date.month}/${date.year}  ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  final String label, range;
  final Color color;

  const _RangeRow(this.label, this.range, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(width: 4, height: 32, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const Gap(12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Text(range, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

// ─── Add Record Bottom Sheet ──────────────────────────────────────────────────

class _AddRecordSheet extends ConsumerStatefulWidget {
  final String userId;
  const _AddRecordSheet({required this.userId});

  @override
  ConsumerState<_AddRecordSheet> createState() => _AddRecordSheetState();
}

class _AddRecordSheetState extends ConsumerState<_AddRecordSheet> {
  final _weightCtrl    = TextEditingController();
  final _bloodSugarCtrl= TextEditingController();
  final _systolicCtrl  = TextEditingController();
  final _diastolicCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _stepsCtrl     = TextEditingController();
  final _sleepCtrl     = TextEditingController();
  final _caloriesCtrl  = TextEditingController();
  bool _loading        = false;

  @override
  void dispose() {
    _weightCtrl.dispose(); _bloodSugarCtrl.dispose();
    _systolicCtrl.dispose(); _diastolicCtrl.dispose();
    _heartRateCtrl.dispose(); _stepsCtrl.dispose();
    _sleepCtrl.dispose(); _caloriesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    final record = HealthRecord(
      id: const Uuid().v4(),
      userId: widget.userId,
      weight:     _weightCtrl.text.isNotEmpty ? double.tryParse(_weightCtrl.text) : null,
      bloodSugar: _bloodSugarCtrl.text.isNotEmpty ? double.tryParse(_bloodSugarCtrl.text) : null,
      systolic:   _systolicCtrl.text.isNotEmpty ? int.tryParse(_systolicCtrl.text) : null,
      diastolic:  _diastolicCtrl.text.isNotEmpty ? int.tryParse(_diastolicCtrl.text) : null,
      heartRate:  _heartRateCtrl.text.isNotEmpty ? int.tryParse(_heartRateCtrl.text) : null,
      steps:      _stepsCtrl.text.isNotEmpty ? int.tryParse(_stepsCtrl.text) : null,
      sleepHours: _sleepCtrl.text.isNotEmpty ? double.tryParse(_sleepCtrl.text) : null,
      calories:   _caloriesCtrl.text.isNotEmpty ? int.tryParse(_caloriesCtrl.text) : null,
      recordedAt: DateTime.now(),
    );
    await ref.read(firestoreServiceProvider).addHealthRecord(record);
    if (mounted) Navigator.pop(context);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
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
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            ),
            const Gap(20),
            const Text('Tambah Rekaman', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const Gap(4),
            const Text('Isi data yang ingin dicatat (kosongkan yang tidak ada)', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const Gap(24),

            _SheetGrid(children: [
              _SheetField(_weightCtrl, 'Berat Badan', 'kg', TextInputType.number),
              _SheetField(_bloodSugarCtrl, 'Gula Darah', 'mg/dL', TextInputType.number),
              _SheetField(_systolicCtrl, 'Sistolik', 'mmHg', TextInputType.number),
              _SheetField(_diastolicCtrl, 'Diastolik', 'mmHg', TextInputType.number),
              _SheetField(_heartRateCtrl, 'Detak Jantung', 'bpm', TextInputType.number),
              _SheetField(_stepsCtrl, 'Langkah', 'steps', TextInputType.number),
              _SheetField(_sleepCtrl, 'Jam Tidur', 'jam', TextInputType.number),
              _SheetField(_caloriesCtrl, 'Kalori', 'kcal', TextInputType.number),
            ]),

            const Gap(24),
            GradientButton(label: 'Simpan Rekaman', loading: _loading, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _SheetGrid extends StatelessWidget {
  final List<Widget> children;
  const _SheetGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.4,
      children: children,
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final TextInputType type;

  const _SheetField(this.ctrl, this.label, this.hint, this.type);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500)),
        const Gap(4),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 11),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
            filled: true,
            fillColor: AppColors.bgSurface,
          ),
        ),
      ],
    );
  }
}

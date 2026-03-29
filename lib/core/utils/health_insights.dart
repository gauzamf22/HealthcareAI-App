// lib/core/utils/health_insights.dart

import '../../models/health_record.dart';

class HealthInsights {
  static List<InsightItem> generate(List<HealthRecord> records) {
    final insights = <InsightItem>[];

    if (records.isEmpty) {
      return [
        InsightItem(
          icon: '📊',
          title: 'Mulai Tracking',
          message: 'Tambahkan data kesehatan pertama Anda untuk mendapatkan insight personal.',
          type: InsightType.info,
        ),
      ];
    }

    final latest = records.last;

    // Blood sugar insight
    if (latest.bloodSugar != null) {
      if (latest.bloodSugar! > 200) {
        insights.add(InsightItem(
          icon: '🍬',
          title: 'Gula Darah Tinggi',
          message: 'Kadar gula Anda ${latest.bloodSugar} mg/dL. Kurangi konsumsi karbohidrat sederhana dan perbanyak minum air putih.',
          type: InsightType.warning,
        ));
      } else if (latest.bloodSugar! < 70) {
        insights.add(InsightItem(
          icon: '⚠️',
          title: 'Gula Darah Rendah',
          message: 'Kadar gula Anda ${latest.bloodSugar} mg/dL. Segera konsumsi makanan bergula dan konsultasikan ke dokter.',
          type: InsightType.danger,
        ));
      } else {
        insights.add(InsightItem(
          icon: '✅',
          title: 'Gula Darah Normal',
          message: 'Kadar gula Anda ${latest.bloodSugar} mg/dL — dalam rentang normal. Pertahankan pola makan sehat!',
          type: InsightType.success,
        ));
      }
    }

    // Blood pressure insight
    if (latest.systolic != null && latest.diastolic != null) {
      if (latest.systolic! >= 140 || latest.diastolic! >= 90) {
        insights.add(InsightItem(
          icon: '❤️',
          title: 'Tekanan Darah Tinggi',
          message: 'Tekanan darah ${latest.systolic}/${latest.diastolic} mmHg. Kurangi garam, hindari stres, dan konsultasikan ke dokter.',
          type: InsightType.danger,
        ));
      } else if (latest.systolic! <= 90 || latest.diastolic! <= 60) {
        insights.add(InsightItem(
          icon: '💧',
          title: 'Tekanan Darah Rendah',
          message: 'Tekanan darah ${latest.systolic}/${latest.diastolic} mmHg. Perbanyak cairan dan kurangi aktivitas berat.',
          type: InsightType.warning,
        ));
      } else {
        insights.add(InsightItem(
          icon: '💪',
          title: 'Tekanan Darah Optimal',
          message: 'Tekanan darah ${latest.systolic}/${latest.diastolic} mmHg — sangat bagus! Terus jaga gaya hidup aktif.',
          type: InsightType.success,
        ));
      }
    }

    // Weight insight
    if (latest.weight != null) {
      if (latest.weight! > 90) {
        insights.add(InsightItem(
          icon: '🏃',
          title: 'Target Kebugaran',
          message: 'Pertimbangkan program olahraga rutin 30 menit/hari dan diet seimbang untuk mencapai berat badan ideal.',
          type: InsightType.info,
        ));
      }
    }

    // Trend analysis
    if (records.length >= 3) {
      final recentWeights = records.reversed.take(3).where((r) => r.weight != null).map((r) => r.weight!).toList();
      if (recentWeights.length >= 3) {
        if (recentWeights[0] > recentWeights[2]) {
          insights.add(InsightItem(
            icon: '📉',
            title: 'Tren Berat Badan',
            message: 'Berat badan Anda cenderung naik dalam 3 pengukuran terakhir. Pertimbangkan untuk meningkatkan aktivitas fisik.',
            type: InsightType.warning,
          ));
        }
      }
    }

    // General tips
    insights.add(InsightItem(
      icon: '💧',
      title: 'Hidrasi Harian',
      message: 'Minum minimal 8 gelas air putih per hari untuk menjaga fungsi organ dan metabolisme optimal.',
      type: InsightType.info,
    ));

    insights.add(InsightItem(
      icon: '😴',
      title: 'Kualitas Tidur',
      message: 'Tidur 7–9 jam per malam membantu pemulihan tubuh, menstabilkan hormon, dan meningkatkan konsentrasi.',
      type: InsightType.info,
    ));

    return insights;
  }
}

enum InsightType { success, warning, danger, info }

class InsightItem {
  final String icon;
  final String title;
  final String message;
  final InsightType type;

  InsightItem({
    required this.icon,
    required this.title,
    required this.message,
    required this.type,
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/data/models/history_recap_response_model.dart';

/// Tes parsing blok `weekly_stats` dari GET /daily-recap (grid statistik di
/// layar "Rekap Emisi Kendaraan").
///
/// Ini regression test untuk kelas bug yang pernah kejadian di proyek ini:
/// frontend sudah di-deploy duluan dengan field baru yang ditandai
/// `required`, sementara backend-nya belum, sehingga seluruh layar Rekap
/// Emisi crash (TypeError) alih-alih sekadar menampilkan angka 0.
void main() {
  Map<String, dynamic> metric(double value, double changePct) => {
        'value': value,
        'change_pct': changePct,
      };

  /// Bentuk response backend versi LAMA - belum punya avg_speed &
  /// efficiency_score.
  Map<String, dynamic> legacyJson() => {
        'total_emission': {
          'value': 6282.1,
          'change_pct': 25.1,
          'co2': 3339.3,
          'ch4': 87.2,
          'n2o': 13.1,
        },
        'total_trips': metric(20, 0),
        'total_distance': metric(769, 2.2),
        'avg_emission_per_km': metric(8.2, 22.4),
      };

  group('WeeklyStatsModel.fromJson - kompatibilitas backend lama', () {
    test('tidak crash walau avg_speed & efficiency_score belum dikirim', () {
      final model = WeeklyStatsModel.fromJson(legacyJson());

      expect(model.avgSpeed.value, 0);
      expect(model.avgSpeed.changePct, 0);
      expect(model.efficiencyScore.value, 0);
      expect(model.efficiencyScore.changePct, 0);
    });

    test('field lama tetap terbaca benar', () {
      final model = WeeklyStatsModel.fromJson(legacyJson());

      expect(model.totalEmission.value, 6282.1);
      expect(model.totalEmission.changePct, 25.1);
      expect(model.totalTrips.value, 20);
      expect(model.totalDistance.value, 769);
      expect(model.avgEmissionPerKm.value, 8.2);
    });

    test('breakdown gas hilang di-default ke 0, bukan error', () {
      final json = legacyJson()
        ..['total_emission'] = {'value': 100.0, 'change_pct': 5.0};

      final model = WeeklyStatsModel.fromJson(json);

      expect(model.totalEmission.co2, 0);
      expect(model.totalEmission.ch4, 0);
      expect(model.totalEmission.n2o, 0);
    });
  });

  group('WeeklyStatsModel.fromJson - backend terbaru', () {
    test('membaca avg_speed & efficiency_score kalau tersedia', () {
      final json = legacyJson()
        ..['avg_speed'] = metric(50.5, 7.3)
        ..['efficiency_score'] = metric(5, 0);

      final model = WeeklyStatsModel.fromJson(json);

      expect(model.avgSpeed.value, 50.5);
      expect(model.avgSpeed.changePct, 7.3);
      expect(model.efficiencyScore.value, 5);
    });

    test('menerima angka bulat (int) dari JSON untuk field double', () {
      // total_trips hampir selalu bulat di response nyata (mis. 20, bukan
      // 20.0) padahal model-nya double.
      final json = legacyJson()
        ..['total_trips'] = {'value': 20, 'change_pct': 0};

      final model = WeeklyStatsModel.fromJson(json);

      expect(model.totalTrips.value, 20.0);
      expect(model.totalTrips.changePct, 0.0);
    });
  });

  group('WeeklyStatsModel.toEntity', () {
    test('breakdown CO2/CH4/N2O dipindah ke field terpisah di entity', () {
      final entity = WeeklyStatsModel.fromJson(legacyJson()).toEntity();

      expect(entity.totalEmission.value, 6282.1);
      expect(entity.totalEmissionCo2Gram, 3339.3);
      expect(entity.totalEmissionCh4Gram, 87.2);
      expect(entity.totalEmissionN2oGram, 13.1);
    });

    test('avg_speed & efficiency_score default ikut terbawa ke entity', () {
      final entity = WeeklyStatsModel.fromJson(legacyJson()).toEntity();

      expect(entity.avgSpeed.value, 0);
      expect(entity.efficiencyScore.value, 0);
    });
  });

  group('StatMetricEntity.isIncrease', () {
    // Menentukan arah & warna panah tren (merah naik / hijau turun).
    test('true hanya kalau perubahan positif', () {
      final naik = StatMetricModel.fromJson(metric(10, 5.2)).toEntity();
      final turun = StatMetricModel.fromJson(metric(10, -5.2)).toEntity();
      final datar = StatMetricModel.fromJson(metric(10, 0)).toEntity();

      expect(naik.isIncrease, isTrue);
      expect(turun.isIncrease, isFalse);
      expect(datar.isIncrease, isFalse, reason: '0% bukan kenaikan');
    });
  });
}

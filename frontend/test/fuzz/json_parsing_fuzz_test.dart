import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';
import 'package:smart_emission_tracker/features/home/data/models/history_response_model.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/models/trip_detail_model.dart';

/// Fuzz testing parser respons server. Aplikasi mempercayai JSON dari API;
/// server yang salah konfigurasi, proxy yang merusak badan, atau penyerang
/// di jalur jaringan bisa mengirim bentuk apa pun. Sifat yang dijaga: parser
/// TIDAK membuang error tak terduga untuk input liar.
///  - Parser tulisan tangan (status maintenance, cuaca) harus kebal: nilai
///    default/null, atau FormatException; TypeError pun dianggap temuan.
///  - Model hasil json_serializable/freezed memang melempar TypeError untuk
///    field wajib yang hilang atau bertipe salah; itu penolakan yang sah
///    (repository menangkapnya sebagai kegagalan respons), begitu pula
///    UnsupportedError dari `Infinity.toInt()`. Yang dijaga di sana:
///    tidak ada jenis error lain (RangeError, StateError, NoSuchMethodError,
///    StackOverflow) dan tidak hang.
///
/// Seed tetap (deterministik); ulang dengan seed lain:
///   flutter test test/fuzz --dart-define=FUZZ_SEED=123
void main() {
  const seed = int.fromEnvironment('FUZZ_SEED', defaultValue: 20261030);
  const rounds = int.fromEnvironment('FUZZ_ROUNDS', defaultValue: 400);
  final random = Random(seed);

  final nasty = <Object?>[
    null,
    true,
    false,
    0,
    -1,
    1,
    9223372036854775807,
    -9223372036854775808,
    1e308,
    -1e308,
    5e-324,
    double.nan,
    double.infinity,
    double.negativeInfinity,
    '',
    ' ',
    'null',
    'NaN',
    '-',
    '1e999',
    '2026-02-30',
    '0000-00-00',
    '24:61:61',
    "' OR '1'='1",
    '<script>alert(1)</script>',
    '../../etc/passwd',
    '😀',
    '\u0000',
    'A' * 5000,
    <Object?>[],
    <String, Object?>{},
  ];
  const keys = [
    'id',
    'status',
    'message',
    'enabled',
    'title',
    'data',
    'items',
    'totals',
    'trends',
    'vehicles',
    'co2',
    'ch4',
    'n2o',
    'distance',
    'distance_km',
    'duration',
    'duration_minutes',
    'start_time',
    'end_time',
    'start_lat',
    'start_lng',
    'end_lat',
    'end_lng',
    'route_points',
    'lat',
    'lng',
    'weather',
    'condition',
    'temperature',
    'is_day',
    'code',
    'eta',
    'until',
    'started_at',
    'created_at',
    'vehicle_name',
    'fuel_type',
    'total_trips',
    'avg_speed_kmh',
  ];

  Object? value(int depth) {
    if (depth >= 3 || random.nextInt(4) > 0) {
      return nasty[random.nextInt(nasty.length)];
    }
    if (random.nextBool()) {
      return List<Object?>.generate(random.nextInt(4), (_) => value(depth + 1));
    }
    return {
      for (var i = 0; i < random.nextInt(5); i++)
        keys[random.nextInt(keys.length)]: value(depth + 1),
    };
  }

  Map<String, dynamic> object() => {
    for (var i = 0; i < random.nextInt(10); i++)
      keys[random.nextInt(keys.length)]: value(0),
  };

  /// Menjalankan parser; error "yang diharapkan" (penolakan sengaja) lolos,
  /// error tipe/null tak terduga dikumpulkan sebagai temuan.
  void expectNoUnexpectedCrash(
    String name,
    void Function(Map<String, dynamic>) parse, {
    bool typeErrorIsRejection = false,
  }) {
    test('$name tidak crash untuk JSON acak (seed $seed)', () {
      final findings = <String>{};
      for (var i = 0; i < rounds; i++) {
        final input = object();
        try {
          parse(input);
        } on FormatException {
          // penolakan sengaja
        } on ArgumentError {
          // penolakan sengaja
        } on TypeError {
          if (!typeErrorIsRejection) {
            findings.add('TypeError: ${_short('$input')}');
          }
        } on UnsupportedError {
          // `(Infinity as num).toInt()` di kode hasil generate; JSON "1e999"
          // memang terbaca sebagai Infinity oleh jsonDecode.
          if (!typeErrorIsRejection) {
            findings.add('UnsupportedError: ${_short('$input')}');
          }
        } catch (e) {
          findings.add('${e.runtimeType}: ${_short('$input')}');
        }
      }
      expect(
        findings,
        isEmpty,
        reason: 'seed $seed:\n${findings.take(8).join('\n')}',
      );
    });
  }

  expectNoUnexpectedCrash(
    'MaintenanceStatus.fromJson',
    MaintenanceStatus.fromJson,
  );
  expectNoUnexpectedCrash(
    'AtmosphereWeather.fromJson',
    AtmosphereWeather.fromJson,
  );
  expectNoUnexpectedCrash(
    'HistoryResponseModel.fromJson',
    HistoryResponseModel.fromJson,
    typeErrorIsRejection: true,
  );
  expectNoUnexpectedCrash(
    'TripDetailModel.fromJson',
    TripDetailModel.fromJson,
    typeErrorIsRejection: true,
  );
}

String _short(String text) =>
    text.length > 160 ? '${text.substring(0, 160)}...' : text;

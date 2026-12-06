import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';

const _seed = int.fromEnvironment('FUZZ_SEED', defaultValue: 20261205);
const _rounds = int.fromEnvironment('FUZZ_ROUNDS', defaultValue: 256);

void _fuzz(String name, int stream, void Function(Random, String) verify) {
  test('$name (seed $_seed; $_rounds cases)', () {
    final random = Random(_seed + stream);
    for (var i = 0; i < _rounds; i++) {
      verify(random, 'seed=$_seed stream=$stream case=$i');
    }
  });
}

void main() {
  _fuzz('FZ-15 weather code classification is total and unavailable returns null', 15, (
    rng,
    context,
  ) {
    final code = rng.nextInt(250) - 50;
    final available = rng.nextInt(5) > 0;
    final payload = <String, Object?>{
      'available': available,
      'weather_code': code,
      'observed_at': 1764910800,
    };

    final weather = AtmosphereWeather.fromJson(payload);
    if (!available) {
      expect(weather, isNull, reason: context);
      return;
    }
    expect(weather, isNotNull, reason: context);
    expect(SkyWeather.values, contains(weather!.kind), reason: context);
  });

  _fuzz('FZ-16 VehicleEntity parses both numeric and stringified integer fields', 16, (
    rng,
    context,
  ) {
    final id = rng.nextInt(100000) + 1;
    final year = 1980 + rng.nextInt(50);
    final cc = 100 + rng.nextInt(6000);
    final asStringYear = rng.nextBool();
    final asStringCc = rng.nextBool();

    final entity = VehicleEntity.fromJson({
      'id': id,
      'vehicle_name': 'Kendaraan-$id',
      'photo': rng.nextBool() ? null : 'vehicles/$id.jpg',
      'fuel_type': rng.nextBool() ? 'Bensin' : 'Solar',
      'year': asStringYear ? '  $year  ' : year,
      'engine_capacity': asStringCc ? '$cc' : cc,
      'status': rng.nextBool() ? 'aktif' : 'nonaktif',
      'plate_number': 'B ${1000 + (id % 8999)} QA',
    });

    expect(entity.id, id, reason: context);
    expect(entity.year, year, reason: context);
    expect(entity.engineCapacity, cc, reason: context);
  });
}

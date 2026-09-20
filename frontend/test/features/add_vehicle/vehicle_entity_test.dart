import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';

/// Respons setelah menyimpan kendaraan pernah berisi tahun sebagai teks
/// ("2016") dan aplikasi gagal dengan "type 'String' is not a subtype of
/// type 'num'". Parser harus menerima angka maupun teks angka.
void main() {
  Map<String, dynamic> json({Object? year = 2016, Object? engine = 1500}) => {
        'id': 7,
        'vehicle_name': 'Avanza',
        'photo': null,
        'fuel_type': 'Bensin',
        'year': year,
        'engine_capacity': engine,
        'status': 'aktif',
        'plate_number': 'B1234XYZ',
      };

  test('menerima tahun dan kapasitas mesin berupa angka', () {
    final v = VehicleEntity.fromJson(json());
    expect(v.year, 2016);
    expect(v.engineCapacity, 1500);
  });

  test('menerima tahun dan kapasitas mesin berupa teks angka', () {
    final v = VehicleEntity.fromJson(json(year: '2016', engine: ' 1500 '));
    expect(v.year, 2016);
    expect(v.engineCapacity, 1500);
  });

  test('menerima angka desimal dari server (mis. 2016.0)', () {
    final v = VehicleEntity.fromJson(json(year: 2016.0, engine: 1500.0));
    expect(v.year, 2016);
    expect(v.engineCapacity, 1500);
  });
}

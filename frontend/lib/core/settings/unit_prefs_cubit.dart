import '../../imports.dart';

/// Satuan tampilan aplikasi. Data di server tetap disimpan dalam satuan
/// metrik agar perhitungan emisi konsisten; preferensi ini untuk tampilan.
enum MeasurementUnit { metric, imperial }

class UnitPrefsCubit extends Cubit<MeasurementUnit> {
  UnitPrefsCubit() : super(MeasurementUnit.metric);

  Future<void> load() async {
    final saved = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.measurementUnit,
    );
    emit(saved == MeasurementUnit.imperial.name
        ? MeasurementUnit.imperial
        : MeasurementUnit.metric);
  }

  Future<void> change(MeasurementUnit unit) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.measurementUnit,
      value: unit.name,
    );
    emit(unit);
  }
}

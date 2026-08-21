import 'package:smart_emission_tracker/imports.dart';

part 'home_tracking_entity.freezed.dart';

@freezed
abstract class HomeTrackingEntity with _$HomeTrackingEntity {
  const HomeTrackingEntity._();

  const factory HomeTrackingEntity({
    double? distance,
    String? duration,
    DateTime? startTime,
    DateTime? endTime,
    double? co2,
    double? n2o,
    double? nmvoc,
    double? eTotal,
    double? speed,
    int? vehicleId,
    String? trafficCondition,
    double? startLat,
    double? startLng,
    double? endLat,
    double? endLng,
    String? startLocationName,
    String? endLocationName,
    double? maxSpeed,
    // Jejak GPS penuh sepanjang trip (dari _routePoints), dipakai layar
    // detail rute - cuma diisi saat isStop:true (bukan tiap update
    // per-detik selama tracking berjalan, supaya payload live update tetap
    // ringan).
    List<Map<String, double>>? routePoints,
  }) = _HomeTrackingEntity;
}

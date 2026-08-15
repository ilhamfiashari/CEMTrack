import 'package:smart_emission_tracker/imports.dart';

import '../../../../add_vehicle/domain/entities/vehicle_entity.dart';
import '../../domain/home_tracking_entity.dart';

part 'dashboard_event.freezed.dart';

@freezed
abstract class DashboardEvent with _$DashboardEvent {
  const factory DashboardEvent.startTracking() = _StartTracking;

  const factory DashboardEvent.stopTracking() = _StopTracking;

  const factory DashboardEvent.updateTrackingData(
      {required HomeTrackingEntity trackingEntity,
      required bool isStop}) = _UpdateTrackingData;

  const factory DashboardEvent.setSelectedVehicle(
      {required VehicleEntity vehicle}) = _SetSelectedVehicle;
}

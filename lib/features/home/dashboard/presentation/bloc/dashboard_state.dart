import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../add_vehicle/domain/entities/vehicle_entity.dart';

part 'dashboard_state.freezed.dart';

@freezed
abstract class DashboardState with _$DashboardState {
  const DashboardState._();

  const factory DashboardState({
    required HomeTrackingEntity trackingEntity,
    @Default(false) bool isLoading,
    @Default(false) bool successUpdateTrackingData,
    String? errorMessage,
    VehicleEntity? selectedVehicle,
  }) = _DashboardState;

  static DashboardState initial() => const DashboardState(
        trackingEntity: HomeTrackingEntity(),
      );
}

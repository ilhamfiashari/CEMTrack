import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../shared/data/model/vehicle_detail_response_model.dart';

class AddVehicleBloc extends Bloc<AddVehicleEvent, AddVehicleState> {
  AddVehicleBloc() : super(AddVehicleState.initial()) {
    on<FetchVehicles>(_onFetchVehicles);
    on<AddVehicle>(_onAddVehicle);
    on<FetchVehicle>(_onFetchVehicle);
    on<EditVehicle>(_onEditVehicle);
  }

  Future<void> _onFetchVehicles(
    FetchVehicles event,
    Emitter<AddVehicleState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final rawResponse = await sl<DioClient>().get(endpoint: '/vehicles');
      final dynamic data = rawResponse is Map<String, dynamic>
          ? rawResponse['data']
          : rawResponse;

      if (data is! List) {
        emit(state.copyWith(isLoading: false, vehicles: const []));
        return;
      }

      final vehicles = data
          .map((item) => VehicleEntity.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();

      emit(state.copyWith(isLoading: false, vehicles: vehicles));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        vehicles: const [],
      ));
    }
  }

  Future<void> _onAddVehicle(
    AddVehicle event,
    Emitter<AddVehicleState> emit,
  ) async {
    emit(state.copyWith(
        isLoading: true, errorMessage: null, isAddSuccess: false));

    try {
      final body = event.request.toJson();
      body['photo'] = MultipartFile.fromBytes(
        await event.request.photo!.readAsBytes(),
        filename: event.request.photo!.name,
      );

      await sl<DioClient>().postMultipartForm(
        endpoint: '/vehicles',
        body: body,
      );

      emit(
        state.copyWith(isLoading: false, isAddSuccess: true),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        vehicles: const [],
      ));
    }
  }

  Future<void> _onFetchVehicle(
    FetchVehicle event,
    Emitter<AddVehicleState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final rawResponse =
          await sl<DioClient>().get(endpoint: '/vehicles/${event.vehicleId}');
      final responseData = VehicleDetailResponseModel.fromJson(rawResponse);

      emit(
        state.copyWith(isLoading: false, vehicle: responseData.data),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onEditVehicle(
    EditVehicle event,
    Emitter<AddVehicleState> emit,
  ) async {
    emit(state.copyWith(
        isLoading: true, errorMessage: null, isEditSuccess: false));

    try {
      final body = event.request.toJson();
      if (event.request.photo != null) {
        body['photo'] = MultipartFile.fromBytes(
          await event.request.photo!.readAsBytes(),
          filename: event.request.photo!.name,
        );
      }

      await sl<DioClient>().postMultipartForm(
        endpoint: '/vehicles/${event.request.id}',
        body: body,
      );

      emit(
        state.copyWith(isLoading: false, isEditSuccess: true),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }
}

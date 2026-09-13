import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/vehicle_refresh_controller.dart';

import '../../../../shared/data/model/vehicle_detail_response_model.dart';

class AddVehicleBloc extends Bloc<AddVehicleEvent, AddVehicleState> {
  final VehicleRefreshController? vehicleRefreshController;

  AddVehicleBloc({this.vehicleRefreshController})
      : super(AddVehicleState.initial()) {
    on<FetchVehicles>(_onFetchVehicles);
    on<AddVehicle>(_onAddVehicle);
    on<FetchVehicle>(_onFetchVehicle);
    on<EditVehicle>(_onEditVehicle);
  }

  VehicleDetailData _savedVehicle(dynamic response,
      {required bool photoUploaded}) {
    if (response is! Map || response['data'] is! Map) {
      throw Exception('Server tidak mengembalikan kendaraan yang tersimpan.');
    }
    final vehicle = VehicleDetailData.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
    if (photoUploaded &&
        NetworkConsts.resolveStorageUrl(vehicle.photo) == null) {
      throw Exception('Foto kendaraan belum tersimpan. Silakan coba kembali.');
    }
    return vehicle;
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
        isLoading: true,
        errorMessage: null,
        isAddSuccess: false,
        isEditSuccess: false));

    try {
      final body = event.request.toJson();
      if (event.request.photo != null) {
        body['photo'] =
            await ImageFileValidator.toMultipartFile(event.request.photo!);
      }

      final response = await sl<DioClient>().postMultipartForm(
        endpoint: '/vehicles',
        body: body,
      );

      final saved =
          _savedVehicle(response, photoUploaded: event.request.photo != null);
      final vehicle = VehicleEntity.fromJson(
          Map<String, dynamic>.from(response['data'] as Map));

      emit(
        state.copyWith(
            isLoading: false,
            isAddSuccess: true,
            vehicle: saved,
            vehicles: [...state.vehicles, vehicle]),
      );
      vehicleRefreshController?.bump();
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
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
        isLoading: true,
        errorMessage: null,
        isEditSuccess: false,
        isAddSuccess: false));

    try {
      final body = event.request.toJson();
      if (event.request.photo != null) {
        body['photo'] =
            await ImageFileValidator.toMultipartFile(event.request.photo!);
      }

      final response = await sl<DioClient>().postMultipartForm(
        endpoint: '/vehicles/${event.request.id}',
        body: body,
      );

      final saved =
          _savedVehicle(response, photoUploaded: event.request.photo != null);
      final vehicle = VehicleEntity.fromJson(
          Map<String, dynamic>.from(response['data'] as Map));

      emit(
        state.copyWith(
            isLoading: false,
            isEditSuccess: true,
            vehicle: saved,
            vehicles: state.vehicles
                .map((item) => item.id == vehicle.id ? vehicle : item)
                .toList()),
      );
      vehicleRefreshController?.bump();
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }
}

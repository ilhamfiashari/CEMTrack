import 'package:smart_emission_tracker/shared/data/model/vehicle_detail_response_model.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';

import 'edit_vehicle_event.dart';
import 'edit_vehicle_state.dart';

class EditVehicleBloc extends Bloc<EditVehicleEvent, EditVehicleState> {
  EditVehicleBloc() : super(EditVehicleState.initial()) {
    on<FetchVehicle>(_onFetchVehicles);
    on<EditVehicle>(_onEditVehicle);
  }

  Future<void> _onFetchVehicles(
    FetchVehicle event,
    Emitter<EditVehicleState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final rawResponse = await sl<DioClient>()
          .get(endpoint: '/admin/vehicles/${event.vehicleId}');
      final responseData = VehicleDetailResponseModel.fromJson(rawResponse);

      emit(
        state.copyWith(isLoading: false, vehicls: responseData.data),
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
    Emitter<EditVehicleState> emit,
  ) async {
    emit(state.copyWith(
        isLoading: true, errorMessage: null, isEditSuccess: false));

    try {
      final body = event.request.toJson();
      if (event.request.photo != null) {
        body['photo'] =
            await ImageFileValidator.toMultipartFile(event.request.photo!);
      }

      final response = await sl<DioClient>().postMultipartForm(
        endpoint: '/admin/vehicles/${event.request.id}',
        body: body,
      );

      if (response is! Map || response['data'] is! Map) {
        throw Exception('Server tidak mengembalikan kendaraan yang tersimpan.');
      }
      final saved = VehicleDetailData.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      );
      if (event.request.photo != null &&
          NetworkConsts.resolveStorageUrl(saved.photo) == null) {
        throw Exception(
            'Foto kendaraan belum tersimpan. Silakan coba kembali.');
      }

      emit(
        state.copyWith(isLoading: false, isEditSuccess: true, vehicls: saved),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }
}

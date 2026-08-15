import 'package:smart_emission_tracker/shared/data/model/vehicle_detail_response_model.dart';
import 'package:smart_emission_tracker/imports.dart';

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
        body['photo'] = MultipartFile.fromBytes(
          await event.request.photo!.readAsBytes(),
          filename: event.request.photo!.name,
        );
      }

      await sl<DioClient>().postMultipartForm(
        endpoint: '/admin/vehicles/${event.request.id}',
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

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/vehicle_refresh_controller.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/shared/data/model/edit_vehicle_request_model.dart';

const _oldVehicle = {
  'id': 1,
  'user_id': 1,
  'vehicle_name': 'Avanza',
  'fuel_type': 'Bensin',
  'year': 2025,
  'engine_capacity': 1500,
  'status': 'aktif',
  'plate_number': 'B1521XYZ',
  'photo': '/storage/vehicles/old.png',
};

class _UploadClient extends DioClient {
  dynamic uploadResponse;
  Map<String, dynamic>? body;

  @override
  Future<dynamic> get(
      {required String endpoint,
      Map<String, dynamic>? queryParameters,
      CancelToken? cancelToken}) async {
    return {'success': true, 'message': 'Fetched', 'data': _oldVehicle};
  }

  @override
  Future<dynamic> postMultipartForm(
      {required String endpoint, required Map<String, dynamic> body}) async {
    this.body = body;
    return uploadResponse;
  }
}

void main() {
  late _UploadClient client;
  late VehicleRefreshController refresh;
  late AddVehicleBloc bloc;
  late int refreshCount;

  setUp(() {
    client = _UploadClient();
    sl.registerSingleton<DioClient>(client);
    refresh = VehicleRefreshController();
    refreshCount = 0;
    refresh.addListener(() => refreshCount++);
    bloc = AddVehicleBloc(vehicleRefreshController: refresh);
  });

  tearDown(() async {
    await bloc.close();
    refresh.dispose();
    sl.unregister<DioClient>();
  });

  Future<void> editPhoto() async {
    final finished = bloc.stream.firstWhere((state) =>
        !state.isLoading &&
        (state.isEditSuccess || state.errorMessage != null));
    bloc.add(AddVehicleEvent.editVehicle(
        request: EditVehicleRequestModel(
      id: 1,
      vehicleName: 'Avanza',
      fueType: 'Bensin',
      year: '2025',
      engineCapacity: '1500',
      status: 'aktif',
      plateNumber: 'B1521XYZ',
      photo: XFile.fromData(
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
          path: 'vehicle.png'),
    )));
    await finished;
  }

  test(
      'saving a vehicle photo immediately updates detail and broadcasts refresh',
      () async {
    client.uploadResponse = {
      'data': {..._oldVehicle, 'photo': '/storage/vehicles/new.png'}
    };
    await editPhoto();

    expect(bloc.state.isEditSuccess, isTrue);
    expect(bloc.state.vehicle?.photo, '/storage/vehicles/new.png');
    expect(refreshCount, 1);
    final photo = client.body!['photo'] as MultipartFile;
    expect(photo.filename, 'vehicle.png');
    expect(photo.contentType.toString(), 'image/png');
  });

  test('empty server response cannot report success or broadcast refresh',
      () async {
    client.uploadResponse = null;
    await editPhoto();

    expect(bloc.state.isEditSuccess, isFalse);
    expect(bloc.state.errorMessage, contains('kendaraan yang tersimpan'));
    expect(refreshCount, 0);
  });

  test('missing saved photo cannot report upload success', () async {
    client.uploadResponse = {
      'data': {..._oldVehicle, 'photo': null}
    };
    await editPhoto();

    expect(bloc.state.isEditSuccess, isFalse);
    expect(bloc.state.errorMessage, contains('Foto kendaraan belum tersimpan'));
    expect(refreshCount, 0);
  });
}

import 'package:flutter_litert/flutter_litert.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/datasources/admin_remote_data_source.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/models/ai_report_raw_response.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/login_log_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/user_trip_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/models/login_log_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/repositories/admin_repository.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../core/error/failures.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource _remoteDataSource;

  AdminRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, AdminDashboardResponse>> getDashboardData({
    String? period,
    int? vehicleId,
  }) async {
    try {
      final response = await _remoteDataSource.getDashboardData(
        period: period,
        vehicleId: vehicleId,
      );
      return Right(AdminDashboardResponse.fromJson(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserManagementResponse>> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) async {
    try {
      final response = await _remoteDataSource.getUsers(
        period: period,
        vehicleId: vehicleId,
        page: page,
        perPage: perPage,
      );
      return Right(UserManagementResponse.fromJson(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserManagementResponse>> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.searchUsers(
        query: query,
        period: period,
        vehicleId: vehicleId,
        cancelToken: cancelToken,
      );
      return Right(UserManagementResponse.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateStatus(
      {required int id, required bool isActive}) async {
    try {
      await _remoteDataSource.updateStatus(id: id, isActive: isActive);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateUserRole(
      {required int id, required String role}) async {
    try {
      await _remoteDataSource.updateUserRole(id: id, role: role);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteUser({required int id}) async {
    try {
      await _remoteDataSource.deleteUser(id: id);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoginLogPageEntity>> getUserLoginLogs({
    required int id,
    int? page,
  }) async {
    try {
      final response =
          await _remoteDataSource.getUserLoginLogs(id: id, page: page);
      final model = LoginLogPageModel.fromJson(response);
      return Right(model.toEntity());
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserTripEntity>>> getUserTrips({
    required int id,
  }) async {
    try {
      final response = await _remoteDataSource.getUserTrips(id: id);
      final list = (response['data'] as List<dynamic>? ?? []).map((json) {
        final map = json as Map<String, dynamic>;
        return UserTripEntity(
          id: map['id'] as int,
          date: map['date'] as String?,
          startLocationName: map['start_location_name'] as String?,
          endLocationName: map['end_location_name'] as String?,
          vehicleName: map['vehicle_name'] as String?,
          distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0.0,
          co2Gram: (map['co2_g'] as num?)?.toDouble() ?? 0.0,
          ch4Gram: (map['ch4_g'] as num?)?.toDouble() ?? 0.0,
          n2oGram: (map['n2o_g'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
      return Right(list);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserTripEntity>>> getVehicleTrips({
    required int id,
  }) async {
    try {
      final response = await _remoteDataSource.getVehicleTrips(id: id);
      final list = (response['data'] as List<dynamic>? ?? []).map((json) {
        final map = json as Map<String, dynamic>;
        return UserTripEntity(
          id: map['id'] as int,
          date: map['date'] as String?,
          startLocationName: map['start_location_name'] as String?,
          endLocationName: map['end_location_name'] as String?,
          distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0.0,
          co2Gram: (map['co2_g'] as num?)?.toDouble() ?? 0.0,
          ch4Gram: (map['ch4_g'] as num?)?.toDouble() ?? 0.0,
          n2oGram: (map['n2o_g'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
      return Right(list);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> getVehicles(
      {required String? name, required String? status}) async {
    try {
      final response =
          await _remoteDataSource.getVehicles(name: name, status: status);
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> updateStatusVehicle(
      {required int id, required bool isActive}) async {
    try {
      final response = await _remoteDataSource.updateStatusVehicle(
          id: id, isActive: isActive);
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> deleteVehicle(
      {required int id}) async {
    try {
      final response = await _remoteDataSource.deleteVehicle(id: id);
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AiReportModel>> getAiReport(String modelType,
      {String? period}) async {
    // Model LSTM di fitur ini butuh SELECT_TF_OPS (Flex delegate) untuk bisa
    // jalan sama sekali - dan Flex TIDAK tersedia di web (baik dari
    // flutter_litert maupun flutter_litert_flex, keduanya cuma stub kosong
    // di web). Blokir di sini dengan pesan jelas, daripada biarkan error
    // teknis mentah dari TFLite muncul ke pengguna.
    if (kIsWeb) {
      return Left(ServerFailure(
        'Laporan AI (prediksi berbasis machine learning) belum tersedia di versi web, karena model prediksi memerlukan dukungan komputasi yang belum ada di browser. Silakan gunakan aplikasi mobile untuk fitur ini.',
      ));
    }

    try {
      final rawData = await _remoteDataSource.getAiReportRaw(period: period);
      final response = AiReportRawResponse.fromJson(rawData);

      // Run recursive inference for both types
      final bensinResult = await _runRecursiveInference(
          response.dataBensin, response.scalers, modelType);
      final dieselResult = await _runRecursiveInference(
          response.dataDiesel, response.scalers, modelType);

      // Combine results for total prediction
      final totalCo2 = bensinResult.co2 + dieselResult.co2;
      final totalCh4 = bensinResult.ch4 + dieselResult.ch4;
      final totalN2o = bensinResult.n2o + dieselResult.n2o;

      // Grouping function for trend display
      List<double> sumLists(List<double> a, List<double> b) {
        return List.generate(a.length, (i) => a[i] + b[i]);
      }

      // Group into exactly 5 points for the UI trend chart (1 current, 4 future)
      Map<String, List<double>> groupData(
          List<double> actual, List<double> predicted) {
        return {
          "actual": actual.isNotEmpty ? [actual.last] : [], // Only current
          "predicted": predicted.take(4).toList() // Next 4
        };
      }

      final groupedCo2 = groupData(
          sumLists(bensinResult.actualCo2Daily, dieselResult.actualCo2Daily),
          sumLists(bensinResult.co2Daily, dieselResult.co2Daily));
      final groupedCh4 = groupData(
          sumLists(bensinResult.actualCh4Daily, dieselResult.actualCh4Daily),
          sumLists(bensinResult.ch4Daily, dieselResult.ch4Daily));
      final groupedN2o = groupData(
          sumLists(bensinResult.actualN2oDaily, dieselResult.actualN2oDaily),
          sumLists(bensinResult.n2oDaily, dieselResult.n2oDaily));

      return Right(AiReportModel.dummy().copyWith(
        co2Prediction: totalCo2,
        ch4Prediction: totalCh4,
        n2oPrediction: totalN2o,
        totalPrediction: totalCo2 + totalCh4 + totalN2o,
        bensinPrediction:
            bensinResult.co2 + bensinResult.ch4 + bensinResult.n2o,
        dieselPrediction:
            dieselResult.co2 + dieselResult.ch4 + dieselResult.n2o,
        bensinDaily: bensinResult.dailyTotals,
        dieselDaily: dieselResult.dailyTotals,
        co2Daily: groupedCo2["predicted"]!,
        ch4Daily: groupedCh4["predicted"]!,
        n2oDaily: groupedN2o["predicted"]!,
        actualCo2Daily: groupedCo2["actual"]!,
        actualCh4Daily: groupedCh4["actual"]!,
        actualN2oDaily: groupedN2o["actual"]!,
        recommendations: response.recommendations,
        xaiBensin: response.xaiBensin,
        xaiDiesel: response.xaiDiesel,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<_InferenceResult> _runRecursiveInference(
      List<AiTimestepResponse> timesteps,
      AiReportScalers scalers,
      String modelType) async {
    final bool isLstm = modelType.toUpperCase() == 'LSTM';
    final String modelFile = isLstm
        ? 'assets/models/model_lstm.tflite'
        : 'assets/models/model_nbeats.tflite';

    Interpreter? interpreter;
    try {
      final interpreterOptions = InterpreterOptions();
      // FlexDelegate (SELECT_TF_OPS) diperlukan model LSTM (lihat catatan di
      // convert_to_tflite pada notebook training) - tidak tersedia di iOS
      // pada build ini (lihat third_party/flutter_litert_flex) maupun di
      // web (diblokir lebih awal di getAiReport()). Android tetap memakainya.
      if (!Platform.isIOS) {
        interpreterOptions.addDelegate(await FlexDelegate.create());
      }

      interpreter = await Interpreter.fromAsset(
        modelFile,
        options: interpreterOptions,
      );

      List<double> dailyTotals = [];
      List<double> co2Daily = [];
      List<double> ch4Daily = [];
      List<double> n2oDaily = [];

      // Calculate absolute actual values for trend
      List<double> actualCo2Daily = timesteps
          .map((s) =>
              (s.f8 * (scalers.co2Max - scalers.co2Min)) + scalers.co2Min)
          .toList();
      List<double> actualCh4Daily = timesteps
          .map((s) =>
              (s.f9 * (scalers.ch4Max - scalers.ch4Min)) + scalers.ch4Min)
          .toList();
      List<double> actualN2oDaily = timesteps
          .map((s) =>
              (s.f10 * (scalers.n2oMax - scalers.n2oMin)) + scalers.n2oMin)
          .toList();

      List<List<double>> currentWindow = timesteps
          .map((step) => [
                step.f1,
                step.f2,
                step.f3,
                step.f4,
                step.f5,
                step.f6,
                step.f7,
                step.f8,
                step.f9,
                step.f10,
                step.f11,
                step.f12,
                step.f13,
                step.f14,
                step.f15,
                step.f16,
                step.f17,
                step.f18,
                step.f19,
                step.f20,
                step.f21,
                step.f22,
                step.f23,
              ])
          .toList();

      double totalCo2 = 0, totalCh4 = 0, totalN2o = 0;

      for (int i = 0; i < 48; i++) {
        final List<dynamic> input;
        if (isLstm) {
          input = [currentWindow];
        } else {
          input = [currentWindow.expand((r) => r).toList()];
        }

        final output = List.generate(1, (_) => List.filled(3, 0.0));
        interpreter.run(input, output);
        final List<double> results = List<double>.from(output[0]);

        // Denormalize and store
        double co2 =
            (results[0] * (scalers.co2Max - scalers.co2Min)) + scalers.co2Min;
        double ch4 =
            (results[1] * (scalers.ch4Max - scalers.ch4Min)) + scalers.ch4Min;
        double n2o =
            (results[2] * (scalers.n2oMax - scalers.n2oMin)) + scalers.n2oMin;

        co2Daily.add(co2);
        ch4Daily.add(ch4);
        n2oDaily.add(n2o);
        dailyTotals.add(co2 + ch4 + n2o);

        totalCo2 += co2;
        totalCh4 += ch4;
        totalN2o += n2o;

        // Shift window for recursive prediction
        currentWindow.removeAt(0);
        List<double> nextStep = List<double>.from(currentWindow.last);
        nextStep[7] = results[0]; // f8: co2
        nextStep[8] = results[1]; // f9: ch4
        nextStep[9] = results[2]; // f10: n2o
        currentWindow.add(nextStep);
      }

      return _InferenceResult(
        co2: totalCo2,
        ch4: totalCh4,
        n2o: totalN2o,
        dailyTotals: dailyTotals,
        co2Daily: co2Daily,
        ch4Daily: ch4Daily,
        n2oDaily: n2oDaily,
        actualCo2Daily: actualCo2Daily,
        actualCh4Daily: actualCh4Daily,
        actualN2oDaily: actualN2oDaily,
      );
    } finally {
      interpreter?.close();
    }
  }
}

class _InferenceResult {
  final double co2, ch4, n2o;
  final List<double> dailyTotals,
      co2Daily,
      ch4Daily,
      n2oDaily,
      actualCo2Daily,
      actualCh4Daily,
      actualN2oDaily;
  _InferenceResult({
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.dailyTotals,
    required this.co2Daily,
    required this.ch4Daily,
    required this.n2oDaily,
    required this.actualCo2Daily,
    required this.actualCh4Daily,
    required this.actualN2oDaily,
  });
}

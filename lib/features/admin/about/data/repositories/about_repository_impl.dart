import 'package:smart_emission_tracker/features/admin/about/data/datasources/about_remote_data_source.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../imports.dart';
import '../../domain/repositories/about_repository.dart';
import '../models/about_model.dart';

class AboutRepositoryImpl implements AboutRepository {
  final AboutRemoteDataSource _remote;
  AboutRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, AboutData?>> getAboutData() async {
    try {
      final response = await _remote.getAboutData();
      return Right(
        AboutResponse.fromJson(response).data,
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AboutData?>> updateData(
      {required String appName,
      required String version,
      required String description}) async {
    try {
      final response = await _remote.updateData(
        name: appName,
        version: version,
        description: description,
      );
      return Right(
        AboutResponse.fromJson(response).data,
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

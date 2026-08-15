import 'package:smart_emission_tracker/imports.dart' show Either;

import '../../../../../core/error/failures.dart';
import '../../data/models/about_model.dart';

abstract class AboutRepository {
  Future<Either<Failure, AboutData?>> getAboutData();
  Future<Either<Failure, AboutData?>> updateData({
    required String appName,
    required String version,
    required String description,
  });
}

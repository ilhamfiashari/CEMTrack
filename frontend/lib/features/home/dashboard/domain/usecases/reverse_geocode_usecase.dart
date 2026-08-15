import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../repositories/tracking_repository.dart';

class ReverseGeocodeUseCase implements UseCase<String?, ReverseGeocodeParams> {
  final TrackingRepository repository;

  ReverseGeocodeUseCase(this.repository);

  @override
  Future<Either<Failure, String?>> call(ReverseGeocodeParams params) async {
    return await repository.reverseGeocode(lat: params.lat, lng: params.lng);
  }
}

class ReverseGeocodeParams {
  final double lat;
  final double lng;

  ReverseGeocodeParams({required this.lat, required this.lng});
}

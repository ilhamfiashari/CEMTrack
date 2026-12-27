import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/usecases/fetch_trip_detail_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';

class _Repository extends Mock implements TripDetailRepository {}

void main() {
  test('jawaban yang datang setelah layar ditutup diabaikan', () async {
    final repository = _Repository();
    final answer = Completer<Either<Failure, TripDetailEntity>>();
    when(
      () => repository.fetchTripDetail(tripId: 1, asAdmin: false),
    ).thenAnswer((_) => answer.future);
    final cubit = TripDetailCubit(
      fetchTripDetailUsecase: FetchTripDetailUsecase(repository: repository),
    );

    final loading = cubit.fetchDetail(1);
    await cubit.close();
    answer.complete(Left(ServerFailure('terlambat')));

    await expectLater(loading, completes);
  });
}

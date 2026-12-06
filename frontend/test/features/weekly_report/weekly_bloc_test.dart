import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/repositories/history_repository.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_history_usecase.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_bloc.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_event.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_state.dart';

class _Repository extends Mock implements HistoryRepository {}

void main() {
  late _Repository repository;
  setUp(() => repository = _Repository());

  final report = HistoryEntity(period: 'monthly', date: '2026-12-01');

  blocTest<WeeklyBloc, WeeklyState>(
    'loads the selected report and clears a previous error',
    build: () {
      when(
        () => repository.getHistory(period: 'monthly', date: '2026-12-01'),
      ).thenAnswer((_) async => Right(report));
      return WeeklyBloc(getHistoryUseCase: GetHistoryUseCase(repository));
    },
    seed: () => const WeeklyState(errorMessage: 'Gagal sebelumnya'),
    act: (bloc) => bloc.add(
      const WeeklyEvent.getReport(period: 'monthly', date: '2026-12-01'),
    ),
    expect: () => [
      const WeeklyState(isLoading: true),
      WeeklyState(history: report),
    ],
    verify: (_) => verify(
      () => repository.getHistory(period: 'monthly', date: '2026-12-01'),
    ).called(1),
  );

  blocTest<WeeklyBloc, WeeklyState>(
    'preserves the last report and ends loading when refresh fails',
    build: () {
      when(
        () => repository.getHistory(period: 'weekly'),
      ).thenAnswer((_) async => Left(ServerFailure('Layanan tidak tersedia')));
      return WeeklyBloc(getHistoryUseCase: GetHistoryUseCase(repository));
    },
    seed: () => WeeklyState(history: report),
    act: (bloc) => bloc.add(const WeeklyEvent.getReport()),
    expect: () => [
      WeeklyState(history: report, isLoading: true),
      WeeklyState(history: report, errorMessage: 'Layanan tidak tersedia'),
    ],
  );
}

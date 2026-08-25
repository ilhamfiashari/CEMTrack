import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/datasources/admin_remote_data_source.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/repositories/admin_repository_impl.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';

class MockAdminRemoteDataSource extends Mock implements AdminRemoteDataSource {}

void main() {
  for (final modelType in ['LSTM', 'N-BEATS']) {
    test('$modelType memakai endpoint AI server pada platform mobile',
        () async {
      final remote = MockAdminRemoteDataSource();
      final repository = AdminRepositoryImpl(remote);
      final expected = AiReportModel.dummy();

      when(
        () => remote.getAiReport(
          modelType: modelType,
          period: 'weekly',
        ),
      ).thenAnswer(
        (_) async => jsonDecode(jsonEncode(expected.toJson())),
      );

      final result = await repository.getAiReport(
        modelType,
        period: 'weekly',
      );

      result.fold(
        (failure) => fail('Request seharusnya berhasil: ${failure.message}'),
        (report) {
          expect(report.totalPrediction, expected.totalPrediction);
          expect(report.bensinDaily.length, 48);
          expect(report.dieselDaily.length, 48);
        },
      );

      verify(
        () => remote.getAiReport(
          modelType: modelType,
          period: 'weekly',
        ),
      ).called(1);
      verifyNoMoreInteractions(remote);
    });
  }
}

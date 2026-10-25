import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';

import '../../features/maintenance/maintenance_test_support.dart';

class _FailingAdapter extends FakeStatusAdapter {
  _FailingAdapter() : super({});

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<List<int>>? requestStream, Future<void>? cancelFuture) {
    calls++;
    throw DioException(
        requestOptions: options, type: DioExceptionType.connectionError);
  }
}

void main() {
  group('MaintenanceStatus', () {
    test('sisa waktu dan progres dihitung dari jendela waktu server', () {
      final start = DateTime.utc(2026, 10, 25, 10);
      final end = DateTime.utc(2026, 10, 25, 12);
      final s = MaintenanceStatus(active: true, startsAt: start, endsAt: end);

      expect(s.remaining(DateTime.utc(2026, 10, 25, 11)),
          const Duration(hours: 1));
      expect(s.remaining(DateTime.utc(2026, 10, 25, 13)), Duration.zero);
      expect(s.progress(DateTime.utc(2026, 10, 25, 11)), closeTo(0.5, 1e-9));
      expect(s.progress(DateTime.utc(2026, 10, 25, 9)), 0.0);
      expect(s.progress(DateTime.utc(2026, 10, 25, 15)), 1.0);
    });

    test('tanpa waktu mulai/selesai progres dan sisa waktu tidak dikarang', () {
      const s = MaintenanceStatus(active: true);
      expect(s.remaining(DateTime.now()), isNull);
      expect(s.progress(DateTime.now()), isNull);
    });

    test('fromJson menolak nilai asing dan merapikan pesan', () {
      final s = MaintenanceStatus.fromJson({
        'active': 'ya', // bukan true -> dianggap tidak aktif
        'message': '   ',
        'ends_at': 12345,
      });
      expect(s.active, isFalse);
      expect(s.message, isNull);
      expect(s.endsAt, isNull);
    });
  });

  group('MaintenanceController', () {
    test(
        'refresh membaca status dan mengoreksi jam perangkat dengan jam server',
        () async {
      final skewedServer = DateTime.now().add(const Duration(minutes: 10));
      final adapter = FakeStatusAdapter(statusJson(
        endsAt: skewedServer.add(const Duration(hours: 1)),
        serverTime: skewedServer,
      ));
      final c = controllerWith(adapter);

      await c.refresh();

      expect(c.isActive, isTrue);
      expect(c.isReachable, isTrue);
      expect(c.lastCheckedAt, isNotNull);
      // now = jam server, bukan jam perangkat (selisih ~10 menit).
      expect(
          c.now.difference(DateTime.now()).inMinutes, inInclusiveRange(9, 10));
      c.dispose();
    });

    test(
        'saat aktif status dipoll berkala, dan polling berhenti begitu selesai',
        () async {
      final adapter = FakeStatusAdapter(
          statusJson(endsAt: DateTime.now().add(const Duration(hours: 1))));
      final c = controllerWith(adapter, poll: const Duration(milliseconds: 40));

      await c.refresh();
      await Future<void>.delayed(const Duration(milliseconds: 220));
      expect(adapter.calls, greaterThan(2));

      adapter.body = statusJson(active: false);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(c.isActive, isFalse);

      final callsAfterEnd = adapter.calls;
      await Future<void>.delayed(const Duration(milliseconds: 160));
      expect(adapter.calls, callsAfterEnd,
          reason: 'tidak ada polling sia-sia saat normal');
      c.dispose();
    });

    test(
        'waktu selesai yang terlewati memicu pemeriksaan sendiri tanpa menunggu poll',
        () async {
      final adapter = FakeStatusAdapter(statusJson(
          endsAt: DateTime.now().add(const Duration(milliseconds: 120))));
      final c = controllerWith(adapter, poll: const Duration(minutes: 10));

      await c.refresh();
      expect(adapter.calls, 1);

      adapter.body = statusJson(active: false);
      await Future<void>.delayed(const Duration(milliseconds: 1500));

      expect(adapter.calls, greaterThanOrEqualTo(2));
      expect(c.isActive, isFalse);
      c.dispose();
    });

    test('jaringan gagal mempertahankan status terakhir (tidak membuka kunci)',
        () async {
      final ok = FakeStatusAdapter(
          statusJson(endsAt: DateTime.now().add(const Duration(hours: 1))));
      final c = controllerWith(ok);
      await c.refresh();
      expect(c.isActive, isTrue);

      final failing = _FailingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = failing;
      final c2 = MaintenanceController(dio: dio);
      c2.reportBlocked({'maintenance': true});
      await c2.refresh();

      expect(c2.isActive, isTrue,
          reason: 'gagal jaringan tidak boleh mematikan maintenance');
      expect(c2.isReachable, isFalse);
      c.dispose();
      c2.dispose();
    });

    test(
        'reportBlocked (503 dari endpoint mana pun) mengaktifkan dan mem-parse status',
        () {
      final c = controllerWith(FakeStatusAdapter({}));
      var notified = 0;
      c.addListener(() => notified++);

      c.reportBlocked({
        'maintenance': true,
        'maintenance_status': statusJson(message: 'Upgrade DB'),
      });

      expect(c.isActive, isTrue);
      expect(c.status.message, 'Upgrade DB');
      expect(notified, greaterThan(0));

      // Tanpa maintenance_status tetap dianggap aktif (server sudah menyatakannya).
      final c2 = controllerWith(FakeStatusAdapter({}));
      c2.reportBlocked({'maintenance': true});
      expect(c2.isActive, isTrue);
      c.dispose();
      c2.dispose();
    });
  });
}

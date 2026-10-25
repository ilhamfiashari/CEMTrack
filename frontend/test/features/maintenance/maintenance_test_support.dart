import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';

/// Adapter Dio palsu: menjawab GET /maintenance/status dengan [body] yang bisa
/// diganti di tengah tes (mis. dari aktif menjadi selesai).
class FakeStatusAdapter implements HttpClientAdapter {
  FakeStatusAdapter(this.body, {this.statusCode = 200});

  Map<String, dynamic> body;
  int statusCode;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls++;
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> statusJson({
  bool active = true,
  DateTime? startsAt,
  DateTime? endsAt,
  String? message,
  DateTime? serverTime,
  bool scheduled = false,
}) =>
    {
      'active': active,
      'scheduled': scheduled,
      'starts_at': startsAt?.toUtc().toIso8601String(),
      'ends_at': endsAt?.toUtc().toIso8601String(),
      'message': message,
      'server_time': (serverTime ?? DateTime.now()).toUtc().toIso8601String(),
    };

MaintenanceController controllerWith(FakeStatusAdapter adapter,
    {Duration poll = const Duration(seconds: 15)}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = adapter;
  return MaintenanceController(dio: dio, pollInterval: poll);
}

/// Controller untuk tes WIDGET: tidak menyentuh jaringan (request Dio tidak
/// bisa selesai di zona waktu palsu milik testWidgets). refresh() hanya
/// menghitung panggilan lalu menerapkan [json] seperti jawaban server.
/// Jalur jaringan sungguhan diuji di maintenance_controller_test.dart.
class FakeMaintenanceController extends MaintenanceController {
  FakeMaintenanceController(this.json)
      : super(pollInterval: const Duration(hours: 1)) {
    reportBlocked({'maintenance_status': json});
  }

  Map<String, dynamic> json;
  int refreshCalls = 0;

  @override
  Future<void> refresh() async {
    refreshCalls++;
    reportBlocked({'maintenance_status': json});
  }
}

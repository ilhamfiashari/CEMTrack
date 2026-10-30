import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';

class _WeatherAdapter implements HttpClientAdapter {
  int calls = 0;
  int status = 200;
  bool waitForFirstCancellation = false;
  late Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    expect(options.path, '/ambient-weather');
    expect(options.headers.containsKey('Authorization'), false);
    if (calls == 1 && waitForFirstCancellation) {
      await cancelFuture!;
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'preview combines time and weather without overwriting live observations',
    () {
      final now = DateTime(2026, 10, 29, 12);
      final controller = AtmosphereController(
        automaticallyRefresh: false,
        now: () => now,
        initialWeather: AtmosphereWeather(
          code: 63,
          observedAt: now,
          isDay: true,
        ),
      );
      addTearDown(controller.dispose);
      for (final phase in SkyPhase.values) {
        controller.preview(phase: phase, weather: SkyWeather.snow);
        expect(controller.isPreview, isTrue);
        expect(controller.conditions.phase, phase);
        expect(controller.conditions.kind, SkyWeather.snow);
      }
      controller.useLiveWeather();
      expect(controller.isPreview, isFalse);
      expect(controller.conditions.now, now);
      expect(controller.conditions.kind, SkyWeather.rain);
    },
  );
  test(
    'one cached request supplies routes; an outage keeps fresh data until expiry',
    () async {
      var now = DateTime(2026, 10, 29, 12);
      final adapter = _WeatherAdapter()
        ..body = {
          'available': true,
          'weather_code': 63,
          'observed_at': now.millisecondsSinceEpoch ~/ 1000,
          'precipitation': 2,
          'wind_speed': 4,
        };
      final controller = AtmosphereController(
        dio: Dio()..httpClientAdapter = adapter,
        now: () => now,
      );
      await controller.refresh();
      await controller.refresh();
      expect(adapter.calls, 1);
      expect(controller.conditions.kind, SkyWeather.rain);

      now = now.add(const Duration(minutes: 11));
      adapter.status = 503;
      await controller.refresh();
      expect(adapter.calls, 2);
      expect(controller.conditions.kind, SkyWeather.rain);

      now = now.add(const Duration(hours: 2));
      expect(controller.conditions.kind, SkyWeather.unknown);
      controller.dispose();
    },
  );

  test('a failed initial request preserves the device-time sky', () async {
    final adapter = _WeatherAdapter()..body = {'available': false};
    final controller = AtmosphereController(
      dio: Dio()..httpClientAdapter = adapter,
      now: () => DateTime(2026, 10, 29, 22),
    );
    await controller.refresh();
    expect(controller.conditions.kind, SkyWeather.unknown);
    expect(controller.conditions.phase, SkyPhase.night);
    controller.dispose();
  });

  test(
    'a canceled route request retries when the next route attaches',
    () async {
      final now = DateTime(2026, 10, 29, 12);
      final adapter = _WeatherAdapter()
        ..waitForFirstCancellation = true
        ..body = {
          'available': true,
          'weather_code': 63,
          'observed_at': now.millisecondsSinceEpoch ~/ 1000,
        };
      final controller = AtmosphereController(
        dio: Dio()..httpClientAdapter = adapter,
        now: () => now,
      );
      addTearDown(controller.dispose);

      controller.attach();
      await pumpEventQueue();
      expect(adapter.calls, 1);
      controller.detach();
      controller.attach();
      await pumpEventQueue();

      expect(adapter.calls, 2);
      expect(controller.conditions.kind, SkyWeather.rain);
      controller.detach();
    },
  );
}

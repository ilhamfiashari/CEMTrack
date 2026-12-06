import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../constants/network_conts.dart';
import 'atmosphere_conditions.dart';

/// One cache/request shared by login, register, and maintenance. No auth token
/// or GPS prompt is needed. Polling runs only while a backdrop is mounted.
class AtmosphereController extends ChangeNotifier with WidgetsBindingObserver {
  AtmosphereController({
    Dio? dio,
    DateTime Function()? now,
    AtmosphereWeather? initialWeather,
    this.automaticallyRefresh = true,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: NetworkConsts.baseUrl,
               connectTimeout: const Duration(seconds: 5),
               receiveTimeout: const Duration(seconds: 9),
               headers: {'Accept': 'application/json'},
             ),
           ),
       _now = now ?? DateTime.now,
       _weather = initialWeather;

  static final shared = AtmosphereController();
  final Dio _dio;
  final DateTime Function() _now;
  final bool automaticallyRefresh;
  CancelToken? _request;
  Timer? _timer;
  AtmosphereWeather? _weather;
  DateTime? _lastAttempt;
  bool _refreshing = false;
  bool _disposed = false;
  int _users = 0;
  SkyPhase? _previewPhase;
  SkyWeather? _previewWeather;

  bool get isPreview => _previewPhase != null || _previewWeather != null;

  AtmosphereConditions get conditions {
    if (!isPreview) return AtmosphereConditions(now: _now(), weather: _weather);
    final today = _now();
    final phase =
        _previewPhase ??
        AtmosphereConditions(now: today, weather: _weather).phase;
    final hour = switch (phase) {
      SkyPhase.sunrise => 6,
      SkyPhase.day => 12,
      SkyPhase.afternoon => 16,
      SkyPhase.sunset => 18,
      SkyPhase.night => 22,
    };
    final time = DateTime(today.year, today.month, today.day, hour);
    final kind = _previewWeather ?? _weather?.kind ?? SkyWeather.clear;
    final code = switch (kind) {
      SkyWeather.unknown || SkyWeather.clear => 0,
      SkyWeather.cloudy => 2,
      SkyWeather.overcast => 3,
      SkyWeather.fog => 45,
      SkyWeather.drizzle => 51,
      SkyWeather.rain => 65,
      SkyWeather.snow => 75,
      SkyWeather.storm => 95,
      SkyWeather.hail => 99,
    };
    return AtmosphereConditions(
      now: time,
      weather: AtmosphereWeather(
        code: code,
        observedAt: time,
        isDay: phase != SkyPhase.night,
        sunrise: [DateTime(today.year, today.month, today.day, 6)],
        sunset: [DateTime(today.year, today.month, today.day, 18)],
        cloudCover: code >= 95
            ? .95
            : code >= 3
            ? .85
            : .25,
        precipitation: code >= 95
            ? 18
            : code == 65
            ? 8
            : code == 51
            ? .4
            : 0,
        windSpeed: code >= 95 ? 18 : 3,
        windGusts: code >= 95 ? 28 : 6,
      ),
    );
  }

  /// A clearly labelled visual preview; real observations remain cached and
  /// become active again as soon as the visitor chooses automatic weather.
  void preview({SkyPhase? phase, SkyWeather? weather}) {
    if (_disposed) return;
    _previewPhase = phase ?? _previewPhase;
    _previewWeather = weather ?? _previewWeather;
    notifyListeners();
  }

  void useLiveWeather() {
    if (_disposed) return;
    _previewPhase = null;
    _previewWeather = null;
    notifyListeners();
  }

  void attach() {
    if (_disposed) return;
    if (_users++ == 0) {
      WidgetsBinding.instance.addObserver(this);
      if (automaticallyRefresh) _start();
    }
  }

  void detach() {
    if (_users == 0) return;
    if (--_users == 0) {
      _timer?.cancel();
      _timer = null;
      _request?.cancel();
      WidgetsBinding.instance.removeObserver(this);
    }
  }

  void _start() {
    unawaited(refresh());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      notifyListeners(); // Move sun / phase even when animations are reduced.
      unawaited(refresh());
    });
  }

  Future<void> refresh({bool force = false}) async {
    if (_disposed ||
        _refreshing ||
        (!automaticallyRefresh && !force) ||
        (!force &&
            _lastAttempt != null &&
            _now().difference(_lastAttempt!) < const Duration(minutes: 10))) {
      return;
    }
    _lastAttempt = _now();
    _refreshing = true;
    try {
      _request = CancelToken();
      final response = await _dio.get<dynamic>(
        '/ambient-weather',
        cancelToken: _request,
      );
      if (response.data is Map && !_disposed) {
        final next = AtmosphereWeather.fromJson(response.data as Map);
        // Keep a still-fresh cached observation through a temporary outage.
        if (next != null) _weather = next;
      }
    } catch (_) {
      // The clock and form remain usable if the provider or backend is offline.
    } finally {
      final wasCancelled = _request?.isCancelled == true;
      _request = null;
      _refreshing = false;
      if (!_disposed && _users > 0) notifyListeners();
      if (wasCancelled) {
        // Moving between public routes can cancel an in-flight request. That
        // cancellation must not consume the ten-minute refresh window.
        _lastAttempt = null;
        if (!_disposed && _users > 0 && automaticallyRefresh) {
          unawaited(refresh());
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _timer?.cancel();
    _timer = null;
    if (state == AppLifecycleState.resumed &&
        _users > 0 &&
        automaticallyRefresh) {
      notifyListeners();
      _start();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _request?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _dio.close(force: true);
    super.dispose();
  }
}

/// Makes previews and tests deterministic without changing production clocks
/// or allowing URL parameters to spoof the live weather.
class AtmosphereScope extends InheritedWidget {
  const AtmosphereScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AtmosphereController controller;

  static AtmosphereController? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AtmosphereScope>()
          ?.controller;

  static AtmosphereController of(BuildContext context) =>
      maybeOf(context) ?? AtmosphereController.shared;

  @override
  bool updateShouldNotify(AtmosphereScope oldWidget) =>
      oldWidget.controller != controller;
}

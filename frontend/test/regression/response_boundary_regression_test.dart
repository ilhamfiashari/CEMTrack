import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';
import 'package:smart_emission_tracker/core/utils/pagination_items.dart';

void main() {
  test('pager keeps a current page immediately after the leading gap', () {
    expect(paginationItems(current: 5, total: 8), [1, null, 4, 5, 6, 7, 8]);
    expect(paginationItems(current: 5, total: 9), [1, null, 4, 5, 6, null, 9]);
  });

  test('maintenance accepts equivalent offsets and reaches zero at expiry', () {
    final status = MaintenanceStatus.fromJson({
      'active': true,
      'starts_at': '2026-12-05T23:30:00+07:00',
      'ends_at': '2026-12-06T00:30:00+07:00',
      'server_time': '2026-12-05T17:00:00Z',
    });
    expect(status.progress(status.serverTime!), .5);
    expect(status.remaining(status.serverTime!), const Duration(minutes: 30));
    final expiry = DateTime.parse('2026-12-05T17:30:00Z');
    expect(status.remaining(expiry), Duration.zero);
    expect(status.progress(expiry), 1);
  });

  test('a missing or inverted schedule has no computable progress', () {
    final now = DateTime.utc(2026, 12, 5, 17);
    final open = MaintenanceStatus(active: true, startsAt: now);
    final inverted = MaintenanceStatus(
      active: true,
      startsAt: now,
      endsAt: now.subtract(const Duration(seconds: 1)),
    );
    expect(open.progress(now), isNull);
    expect(open.remaining(now), isNull);
    expect(inverted.progress(now), isNull);
    expect(inverted.remaining(now), Duration.zero);
  });

  test('fresh future weather uses the same inclusive freshness window', () {
    final now = DateTime.utc(2026, 12, 5, 11);
    AtmosphereConditions relative(int seconds) => AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: 96,
        observedAt: now.add(Duration(seconds: seconds)),
      ),
    );

    expect(relative(5400).kind, SkyWeather.hail);
    expect(relative(5400).rainStrength, .95);
    expect(relative(5401).kind, SkyWeather.unknown);
    expect(relative(5401).rainStrength, 0);
  });
}

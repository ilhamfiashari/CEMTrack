import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/utils/pagination_items.dart';

void main() {
  test('total kecil menampilkan semua halaman', () {
    expect(paginationItems(current: 1, total: 1), [1]);
    expect(paginationItems(current: 3, total: 7), [1, 2, 3, 4, 5, 6, 7]);
  });

  test('halaman awal: 1 2 3 4 5 … total', () {
    for (final page in [1, 2, 3, 4]) {
      expect(
          paginationItems(current: page, total: 27), [1, 2, 3, 4, 5, null, 27]);
    }
  });

  test('halaman tengah: 1 … p-1 p p+1 … total', () {
    expect(paginationItems(current: 14, total: 27),
        [1, null, 13, 14, 15, null, 27]);
    expect(
        paginationItems(current: 5, total: 27), [1, null, 4, 5, 6, null, 27]);
  });

  test('halaman akhir: 1 … total-4 .. total', () {
    for (final page in [24, 25, 26, 27]) {
      expect(paginationItems(current: page, total: 27),
          [1, null, 23, 24, 25, 26, 27]);
    }
  });

  test('panjang daftar tidak pernah lebih dari 7 dan halaman aktif selalu ada',
      () {
    for (final total in [8, 9, 24, 100, 1000]) {
      for (var page = 1; page <= total; page++) {
        final items = paginationItems(current: page, total: total);
        expect(items.length, lessThanOrEqualTo(7));
        expect(items.contains(page), isTrue, reason: 'p=$page total=$total');
        expect(items.first, 1);
        expect(items.last, total);
      }
    }
  });

  test('nilai di luar jangkauan dijepit dan total nol kosong', () {
    expect(paginationItems(current: 99, total: 3), [1, 2, 3]);
    expect(paginationItems(current: 0, total: 27), [1, 2, 3, 4, 5, null, 27]);
    expect(paginationItems(current: 1, total: 0), isEmpty);
  });
}

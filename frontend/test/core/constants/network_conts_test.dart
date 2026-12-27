import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/constants/network_conts.dart';

void main() {
  group('NetworkConsts.originFor', () {
    test(
      'halaman localhost memakai asalnya sendiri (diteruskan server lokal)',
      () {
        expect(
          NetworkConsts.originFor(
            isWeb: true,
            page: Uri.parse('http://localhost:5001/login'),
          ),
          'http://localhost:5001',
        );
      },
    );

    test('selain itu selalu produksi lewat HTTPS', () {
      for (final page in [
        'https://cemtrack.id/login',
        'http://localhost.jahat.example/login',
        'http://192.168.1.4:5001/',
      ]) {
        expect(
          NetworkConsts.originFor(isWeb: true, page: Uri.parse(page)),
          'https://cemtrack.id',
        );
      }
      expect(
        NetworkConsts.originFor(isWeb: false, page: Uri.parse('file:///')),
        'https://cemtrack.id',
      );
    });
  });

  group('NetworkConsts.resolveStorageUrl', () {
    test('null/kosong/"null" -> null (belum ada foto)', () {
      expect(NetworkConsts.resolveStorageUrl(null), isNull);
      expect(NetworkConsts.resolveStorageUrl(''), isNull);
      expect(NetworkConsts.resolveStorageUrl('null'), isNull);
    });

    test('path relatif digabung baseUrlStorage yang aktif', () {
      expect(
        NetworkConsts.resolveStorageUrl('/storage/vehicles/abc123.png'),
        '${NetworkConsts.baseUrlStorage}/api/media/vehicles/abc123.png',
      );
    });

    test('URL absolut yang host/port-nya SALAH (mis. dibekukan APP_URL '
        'tanpa port saat upload) - path "/storage/..."-nya diambil ulang '
        'dan digabung baseUrlStorage yang aktif sekarang, bukan percaya '
        'host lama', () {
      expect(
        NetworkConsts.resolveStorageUrl(
          'http://localhost/storage/vehicles/abc123.png',
        ),
        '${NetworkConsts.baseUrlStorage}/api/media/vehicles/abc123.png',
      );
    });

    test(
      'URL absolut eksternal murni (data dummy lama) dipakai apa adanya',
      () {
        const external = 'https://placeholder.com/foo/bar.png';
        expect(NetworkConsts.resolveStorageUrl(external), external);
      },
    );

    test('URL absolut yang HOST-nya sudah benar tetap dipakai apa adanya', () {
      final correct = '${NetworkConsts.baseUrlStorage}/storage/users/x.png';
      expect(
        NetworkConsts.resolveStorageUrl(correct),
        '${NetworkConsts.baseUrlStorage}/api/media/users/x.png',
      );
    });

    test('normalisasi tetap sama saat URL media sudah dinormalisasi', () {
      final media = '${NetworkConsts.baseUrlStorage}/api/media/users/x.png';
      expect(NetworkConsts.resolveStorageUrl(media), media);
      expect(NetworkConsts.resolveStorageUrl(' storage/users/x.png '), media);
    });
  });
}

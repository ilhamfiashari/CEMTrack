import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/routes.dart';

/// Penjaga rute adalah kontrol akses, jadi aturannya dikunci dengan tes -
/// bukan cuma diperiksa manual sekali saat ditulis. Sebelum penjaga ini ada,
/// mengetik '/admin/home' di address bar (tanpa login, atau login sebagai
/// user biasa) tetap merender halaman admin sampai request API-nya gagal.
void main() {
  group('belum login', () {
    test(
        'kembalian redirect Google (?google_redirect_code) tidak boleh berhenti '
        'di splash/landing, harus ke login supaya kodenya ditukar jadi sesi',
        () {
      for (final path in [Routes.splash, Routes.landing]) {
        expect(
          guardRedirect(
            isLoggedIn: false,
            isAdmin: false,
            path: path,
            hasGoogleRedirectCode: true,
          ),
          Routes.login,
        );
      }
      // Tanpa kode, splash/landing tetap terbuka seperti biasa.
      expect(
        guardRedirect(isLoggedIn: false, isAdmin: false, path: Routes.landing),
        isNull,
      );
      // Kode tidak mengubah aturan untuk pengguna yang sudah login.
      expect(
        guardRedirect(
          isLoggedIn: true,
          isAdmin: false,
          path: Routes.landing,
          hasGoogleRedirectCode: true,
        ),
        Routes.home,
      );
    });

    test('semua halaman terlindungi dialihkan ke login', () {
      for (final path in [
        Routes.home,
        Routes.adminHome,
        Routes.about,
        Routes.questions,
        Routes.addVehicle,
        Routes.weeklyReport,
        Routes.userQuestions,
        '/admin/eco-tips',
        '/admin/questions/add',
      ]) {
        expect(
          guardRedirect(isLoggedIn: false, isAdmin: false, path: path),
          Routes.login,
          reason: '$path harus dipotong ke login saat belum login',
        );
      }
    });

    test('alur autentikasi tetap bisa dibuka', () {
      for (final path in [
        Routes.splash,
        Routes.landing,
        Routes.login,
        Routes.register,
        Routes.forgotPassword,
        Routes.inputOtp,
        Routes.changePassword,
      ]) {
        expect(
          guardRedirect(isLoggedIn: false, isAdmin: false, path: path),
          isNull,
          reason: '$path harus tetap terbuka tanpa login',
        );
      }
    });
  });

  group('login sebagai user biasa', () {
    String? guard(String path) =>
        guardRedirect(isLoggedIn: true, isAdmin: false, path: path);

    test('area admin diblokir dan dikembalikan ke beranda user', () {
      for (final path in [
        Routes.adminHome,
        Routes.about,
        Routes.questions,
        Routes.addQuestions,
        Routes.ecoTips,
        Routes.emissionInsight,
        Routes.privacyPolicy,
      ]) {
        expect(guard(path), Routes.home,
            reason: '$path tidak boleh terbuka untuk role user');
      }
    });

    test('halamannya sendiri boleh dibuka', () {
      expect(guard(Routes.home), isNull);
      expect(guard(Routes.addVehicle), isNull);
      expect(guard(Routes.weeklyReport), isNull);
    });

    test('layar login tidak bisa dibuka lagi saat sesi aktif', () {
      expect(guard(Routes.login), Routes.home);
      expect(guard(Routes.register), Routes.home);
    });
  });

  group('login sebagai admin/superadmin', () {
    String? guard(String path) =>
        guardRedirect(isLoggedIn: true, isAdmin: true, path: path);

    test('area admin terbuka', () {
      expect(guard(Routes.adminHome), isNull);
      expect(guard(Routes.about), isNull);
      expect(guard(Routes.ecoTips), isNull);
    });

    test('area user dialihkan ke beranda admin', () {
      expect(guard(Routes.home), Routes.adminHome);
      expect(guard(Routes.weeklyReport), Routes.adminHome);
    });

    test('layar login tidak bisa dibuka lagi saat sesi aktif', () {
      expect(guard(Routes.login), Routes.adminHome);
    });
  });

  test('splash tetap jadi pintu masuk untuk semua status', () {
    // SplashScreen yang mengarahkan ulang sesuai role, jadi penjaga tidak
    // boleh ikut memotongnya - kalau dipotong, layar merek tidak pernah
    // tampil dan pengalihan berbasis role kehilangan satu-satunya pemicu.
    expect(
        guardRedirect(isLoggedIn: false, isAdmin: false, path: Routes.splash),
        isNull);
    expect(guardRedirect(isLoggedIn: true, isAdmin: false, path: Routes.splash),
        isNull);
    expect(guardRedirect(isLoggedIn: true, isAdmin: true, path: Routes.splash),
        isNull);
  });

  group('mode maintenance', () {
    String? guard({
      required bool isLoggedIn,
      required bool isAdmin,
      required String path,
      bool active = true,
      bool googleCode = false,
    }) =>
        guardRedirect(
          isLoggedIn: isLoggedIn,
          isAdmin: isAdmin,
          path: path,
          maintenanceActive: active,
          hasGoogleRedirectCode: googleCode,
        );

    test(
        'pengunjung dibatasi ke layar maintenance, pintu login, dan pemulihan password',
        () {
      for (final path in [
        Routes.maintenance,
        Routes.login,
        Routes.forgotPassword,
        Routes.inputOtp,
        Routes.changePassword
      ]) {
        expect(guard(isLoggedIn: false, isAdmin: false, path: path), isNull,
            reason: '$path harus tetap terbuka bagi admin yang belum login');
      }
      for (final path in [
        Routes.splash,
        Routes.landing,
        Routes.register,
        Routes.home,
        Routes.adminHome
      ]) {
        expect(guard(isLoggedIn: false, isAdmin: false, path: path),
            Routes.maintenance,
            reason: '$path harus dialihkan ke layar maintenance');
      }
    });

    test(
        'pengguna biasa yang sudah login hanya boleh melihat layar maintenance',
        () {
      expect(guard(isLoggedIn: true, isAdmin: false, path: Routes.maintenance),
          isNull);
      for (final path in [
        Routes.home,
        Routes.login,
        Routes.weeklyReport,
        Routes.adminHome,
        Routes.splash
      ]) {
        expect(guard(isLoggedIn: true, isAdmin: false, path: path),
            Routes.maintenance,
            reason: '$path tidak boleh dibuka pengguna biasa saat maintenance');
      }
    });

    test(
        'admin tidak terpengaruh dan layar maintenance melemparnya ke beranda admin',
        () {
      expect(guard(isLoggedIn: true, isAdmin: true, path: Routes.adminHome),
          isNull);
      expect(
          guard(isLoggedIn: true, isAdmin: true, path: '/admin/about'), isNull);
      expect(guard(isLoggedIn: true, isAdmin: true, path: Routes.maintenance),
          Routes.adminHome);
    });

    test(
        'kode redirect Google tidak tersesat ke layar maintenance (admin masuk lewat Google)',
        () {
      for (final path in [Routes.splash, Routes.landing]) {
        expect(
            guard(
                isLoggedIn: false,
                isAdmin: false,
                path: path,
                googleCode: true),
            Routes.login);
      }
    });

    test('begitu maintenance selesai layar maintenance otomatis ditinggalkan',
        () {
      expect(
          guard(
              isLoggedIn: false,
              isAdmin: false,
              path: Routes.maintenance,
              active: false),
          Routes.login);
      expect(
          guard(
              isLoggedIn: true,
              isAdmin: false,
              path: Routes.maintenance,
              active: false),
          Routes.home);
      expect(
          guard(
              isLoggedIn: true,
              isAdmin: true,
              path: Routes.maintenance,
              active: false),
          Routes.adminHome);
      // Dan aturan normal kembali berlaku.
      expect(
          guard(
              isLoggedIn: false,
              isAdmin: false,
              path: Routes.home,
              active: false),
          Routes.login);
      expect(
          guard(
              isLoggedIn: true,
              isAdmin: false,
              path: Routes.home,
              active: false),
          isNull);
    });
  });
}

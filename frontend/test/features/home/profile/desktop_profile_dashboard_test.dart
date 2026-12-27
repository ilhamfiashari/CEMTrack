import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_my_login_history_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/desktop_profile_dashboard.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';

import '../../../helpers/widget_test_helper.dart';

class _FakeHistoryProfileRepository extends _StubProfileRepositoryBase {
  final LoginHistoryPageEntity page;
  _FakeHistoryProfileRepository(this.page);

  @override
  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  }) async => Right(this.page);
}

class _FailingHistoryProfileRepository extends _StubProfileRepositoryBase {
  @override
  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  }) async => Left(ServerFailure('boom'));
}

/// Stub minimal untuk method [ProfileRepository] yang TIDAK dipakai test di
/// berkas ini - dibuat abstrak supaya subclass di atas cukup override
/// getMyLoginHistory() saja.
abstract class _StubProfileRepositoryBase implements ProfileRepository {
  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async => throw UnimplementedError();

  @override
  Future<Either<Failure, AboutAppData>> getAbout() async =>
      throw UnimplementedError();
}

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerProfileUseCaseStubs();
    registerHeaderWidgetUseCaseStubs();
  });

  tearDown(() {
    unregisterThemeCubit();
    unregisterNotificationPrefsCubit();
    unregisterProfileUseCaseStubs();
    unregisterHeaderWidgetUseCaseStubs();
  });

  final user = UserEntity(
    id: 1,
    name: 'Budi Santoso',
    userName: 'budisantoso',
    email: 'budi.santoso@example.com',
    role: 'user',
    phone: '0812 3456 7890',
    gender: 'Laki-laki',
    dateOfBirth: DateTime(1990, 3, 15),
    address: 'Jl. Melati No. 12, Bandung',
    provider: 'google',
    createdAt: DateTime(2024, 1, 10),
  );

  Future<void> pumpDashboard(
    WidgetTester tester,
    Size size, {
    UserEntity? withUser,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ThemeCubit>.value(
          value: sl<ThemeCubit>(),
          child: BlocProvider<LocaleCubit>.value(
            value: sl<LocaleCubit>(),
            child: Scaffold(
              body: DesktopProfileDashboard(
                user: withUser,
                recap: null,
                onEditProfile: () {},
                onHistoryTap: () {},
                onVehiclesTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // Beri kesempatan _loadActivity() (FutureBuilder-like setState di
    // initState) selesai sebelum verifikasi layout.
    await tester.pump();
  }

  testWidgets('lengkap dengan data user tanpa overflow di 1440px', (
    tester,
  ) async {
    await pumpDashboard(tester, const Size(1440, 1400), withUser: user);

    // Nama tampil dua kali (kartu hero + baris "Nama Lengkap" di Informasi
    // Pribadi) - memang disengaja, bukan duplikasi keliru.
    expect(find.text('Budi Santoso'), findsWidgets);
    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Aktivitas Akun'), findsOneWidget);
    expect(find.text('Jl. Melati No. 12, Bandung'), findsOneWidget);
    // Keamanan Akun & Preferensi SENGAJA tidak ada lagi di sini - itu
    // sekarang cuma ada di menu Pengaturan (lihat settings_widget_test.dart),
    // supaya tidak duplikat di dua tempat.
    expect(find.text('Keamanan Akun'), findsNothing);
    expect(find.text('Preferensi'), findsNothing);
    expect(find.text('Login dengan Google'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('status akun "Aktif" ditampilkan hijau, "Nonaktif" merah', (
    tester,
  ) async {
    await pumpDashboard(tester, const Size(1440, 1400), withUser: user);
    // MiniStatCard merender value lewat Text.rich(TextSpan(children: [...]))
    // - warnanya ada di TextSpan anak pertama, bukan di Text.style langsung.
    final activeRoot =
        tester.widget<Text>(find.text('Aktif')).textSpan as TextSpan;
    final activeSpan = activeRoot.children!.first as TextSpan;
    expect(activeSpan.style?.color, colorSuccess);

    final inactiveUser = UserEntity(
      id: user.id,
      name: user.name,
      userName: user.userName,
      email: user.email,
      isActive: false,
    );
    await pumpDashboard(tester, const Size(1440, 1400), withUser: inactiveUser);
    final inactiveRoot =
        tester.widget<Text>(find.text('Nonaktif')).textSpan as TextSpan;
    final inactiveSpan = inactiveRoot.children!.first as TextSpan;
    expect(inactiveSpan.style?.color, AppPalette.light.danger);
  });

  testWidgets(
    'kartu banner (kiri) dan kartu Informasi Pribadi (kanan) rata atas - '
    'layout baru: kiri banner+Aktivitas Akun, kanan Informasi Pribadi+tips',
    (tester) async {
      await pumpDashboard(tester, const Size(1440, 1400), withUser: user);

      final bannerTopLeft = tester.getTopLeft(
        find.byKey(const Key('profile_banner_card')),
      );
      final infoTopLeft = tester.getTopLeft(
        find.byKey(const Key('personal_info_card')),
      );
      expect((bannerTopLeft.dy - infoTopLeft.dy).abs(), lessThan(4));

      // Informasi Pribadi (kanan) harus di sebelah kanan banner (kiri), bukan
      // di bawahnya - membuktikan sudah pindah kolom, bukan cuma pindah urutan
      // dalam kolom yang sama.
      final bannerLeft = bannerTopLeft.dx;
      expect(infoTopLeft.dx, greaterThan(bannerLeft));

      // Aktivitas Akun ada di KOLOM KIRI (x sama dengan banner), bukan kanan.
      final activityLeft = tester.getTopLeft(find.text('Aktivitas Akun')).dx;
      // Judul berada di dalam panel, jadi bergeser selebar padding-nya.
      expect(activityLeft - bannerLeft, inInclusiveRange(0, 24));
      expect(activityLeft, lessThan(infoTopLeft.dx));
    },
  );

  testWidgets('kartu Aktivitas Akun menampilkan tabel riwayat login (waktu, '
      'perangkat, lokasi, IP, status)', (tester) async {
    if (sl.isRegistered<GetMyLoginHistoryUseCase>()) {
      sl.unregister<GetMyLoginHistoryUseCase>();
    }
    sl.registerFactory<GetMyLoginHistoryUseCase>(
      () => GetMyLoginHistoryUseCase(
        _FakeHistoryProfileRepository(
          LoginHistoryPageEntity(
            items: [
              LoginHistoryEntryEntity(
                id: 1,
                ipAddress: '182.3.xxx.xxx',
                userAgent:
                    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0',
                loggedInAt: DateTime(2026, 9, 18, 16, 12),
                location: 'Jakarta, Indonesia',
                isCurrentSession: true,
              ),
            ],
            currentPage: 1,
            lastPage: 1,
            total: 1,
          ),
        ),
      ),
    );

    await pumpDashboard(tester, const Size(1440, 1400), withUser: user);

    expect(find.text('Waktu'), findsOneWidget);
    expect(find.text('Perangkat'), findsOneWidget);
    expect(find.text('Lokasi'), findsOneWidget);
    expect(find.text('Alamat IP'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Chrome di Windows'), findsOneWidget);
    expect(find.text('Jakarta, Indonesia'), findsOneWidget);
    expect(find.text('182.3.xxx.xxx'), findsOneWidget);
    expect(find.text('Aktif sekarang'), findsOneWidget);
  });

  testWidgets(
    'kartu Aktivitas Akun menampilkan pesan kosong kalau belum ada riwayat',
    (tester) async {
      // registerProfileUseCaseStubs() (dipanggil di setUp) default
      // mengembalikan riwayat login kosong.
      await pumpDashboard(tester, const Size(1440, 1400), withUser: user);
      expect(find.text('Belum ada riwayat'), findsOneWidget);
    },
  );

  testWidgets(
    'kartu Aktivitas Akun menampilkan pesan error+tombol coba lagi (BUKAN '
    'pesan kosong) kalau request-nya gagal - regresi bug myLoginLogs() '
    'yang sempat balas error tapi UI-nya kelihatan sama seperti kosong',
    (tester) async {
      if (sl.isRegistered<GetMyLoginHistoryUseCase>()) {
        sl.unregister<GetMyLoginHistoryUseCase>();
      }
      sl.registerFactory<GetMyLoginHistoryUseCase>(
        () => GetMyLoginHistoryUseCase(_FailingHistoryProfileRepository()),
      );

      await pumpDashboard(tester, const Size(1440, 1400), withUser: user);

      expect(find.text('Gagal memuat riwayat login.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Belum ada riwayat'), findsNothing);
    },
  );

  testWidgets('tanpa data user (belum termuat) tetap aman tanpa overflow', (
    tester,
  ) async {
    await pumpDashboard(tester, const Size(1440, 1400), withUser: null);

    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('lebar sempit (tablet 900px) tetap satu kolom tanpa overflow', (
    tester,
  ) async {
    await pumpDashboard(tester, const Size(900, 2200), withUser: user);

    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Aktivitas Akun'), findsOneWidget);
    expectNoOverflow(tester);
  });
}

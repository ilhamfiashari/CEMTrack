import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_dashboard.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../helpers/widget_test_helper.dart';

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
              body: ProfileDashboard(
                user: withUser,
                recap: null,
                onEditProfile: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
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
    // Riwayat login hanya ada di Pengaturan > Riwayat Aktivitas.
    expect(find.text('Riwayat Login'), findsNothing);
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

  testWidgets('layar lebar: identitas di atas ringkasan, informasi pribadi di '
      'kolom kanan', (tester) async {
    await pumpDashboard(tester, const Size(1440, 1400), withUser: user);

    final banner = tester.getRect(find.byKey(const Key('profile_banner_card')));
    final info = tester.getRect(find.byKey(const Key('personal_info_card')));
    final stats = tester.getRect(find.byType(MiniStatCardGrid));
    expect((banner.top - info.top).abs(), lessThan(4));
    expect(info.left, greaterThan(banner.right));
    expect(stats.top, greaterThan(banner.bottom));
    expect(stats.right, lessThan(info.left));
  });

  testWidgets('HP: identitas, ringkasan, lalu informasi pribadi', (
    tester,
  ) async {
    await pumpDashboard(tester, const Size(390, 2200), withUser: user);

    final banner = tester.getRect(find.byKey(const Key('profile_banner_card')));
    final info = tester.getRect(find.byKey(const Key('personal_info_card')));
    final stats = tester.getRect(find.byType(MiniStatCardGrid));
    expect(stats.top, greaterThan(banner.bottom));
    expect(info.top, greaterThan(stats.bottom));
    expectNoOverflow(tester);
  });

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
    expectNoOverflow(tester);
  });
}

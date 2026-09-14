import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc authBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    // UpdatePasswordDialog membuat AuthBloc sendiri lewat sl<AuthBloc>()
    // (pola yang sama seperti UpdatePasswordScreen) - daftarkan mock
    // sebagai factory-nya di sini.
    authBloc = MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthState.initial(),
    );
    if (sl.isRegistered<AuthBloc>()) sl.unregister<AuthBloc>();
    sl.registerFactory<AuthBloc>(() => authBloc);
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<AuthBloc>()) sl.unregister<AuthBloc>();
  });

  Future<void> pumpAndOpen(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => UpdatePasswordDialog.show(context),
                child: const Text('Ubah Password'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ubah Password'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'popup tampil dengan lebar terbatas, bukan selebar layar '
      'desktop, tanpa overflow', (tester) async {
    await pumpAndOpen(tester, const Size(1440, 900));

    expect(find.text('Password Lama'), findsOneWidget);
    expect(find.text('Password Baru'), findsOneWidget);
    expect(find.text('Konfirmasi Password Baru'), findsOneWidget);
    expect(find.text('Simpan Password'), findsOneWidget);

    // Ukur permukaan Material dialog yang sebenarnya (bukan widget Dialog
    // itu sendiri - itu bisa melaporkan ukuran pembungkus/barrier yang
    // menutupi seluruh layar, bukan kotak dialog yang terlihat).
    final materialSize = tester.getSize(find
        .descendant(
          of: find.byType(Dialog),
          matching: find.byType(Material),
        )
        .first);
    expect(materialSize.width, lessThan(600),
        reason: 'Popup ubah password harus tetap terbatas lebarnya di '
            'layar desktop, bukan melebar penuh seperti sebelumnya.');
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP pendek', (tester) async {
    await pumpAndOpen(tester, const Size(375, 667));

    expect(find.text('Simpan Password'), findsOneWidget);
    expectNoOverflow(tester);
  });
}

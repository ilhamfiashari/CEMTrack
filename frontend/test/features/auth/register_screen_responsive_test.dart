import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/register/register_screen.dart';

import '../../helpers/widget_test_helper.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc authBloc;

  setUp(() {
    registerThemeCubit();
    authBloc = MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthState.initial(),
    );
  });

  tearDown(() async {
    await authBloc.close();
    unregisterThemeCubit();
  });

  Future<void> pumpScreen(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const RegisterScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('desktop menampilkan form daftar satu layar', (tester) async {
    await pumpScreen(tester, const Size(1440, 900));

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('desktop pendek tetap satu layar tanpa overflow', (tester) async {
    await pumpScreen(tester, const Size(1366, 768));

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Sudah punya akun? '), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap responsif dan seluruh field tersedia',
      (tester) async {
    await pumpScreen(tester, const Size(390, 844));

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.text('Daftar dengan Google'), findsOneWidget);
    expectNoOverflow(tester);
  });
}

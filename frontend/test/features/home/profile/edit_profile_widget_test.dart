import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/textformfield.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerProfileUseCaseStubs();
  });

  tearDown(() {
    unregisterThemeCubit();
    unregisterProfileUseCaseStubs();
  });

  const user = UserModel(
    id: 1,
    name: 'Budi Santoso',
    userName: 'budisantoso',
    email: 'budi.santoso@example.com',
  );

  Future<void> pumpDialog(WidgetTester tester, Size size) async {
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
          child: BlocProvider<ProfileBloc>(
            create: (_) => ProfileBloc(
              updateProfileUsecase: sl(),
              getAboutUsecase: sl(),
            ),
            child: const Scaffold(
              body: Center(
                child: Dialog(
                  child: EditProfileWidget(user: user),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
      'field baru (telepon/tanggal lahir/gender/alamat) tampil tanpa overflow '
      'di layar HP pendek (mis. SE 375x667)', (tester) async {
    await pumpDialog(tester, const Size(375, 667));

    expect(find.text('Nomor Telepon'), findsOneWidget);
    expect(find.text('Tanggal Lahir'), findsOneWidget);
    expect(find.text('Jenis Kelamin'), findsOneWidget);
    expect(find.text('Alamat'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
      'lebar tetap terbatas di layar desktop, tidak melebar penuh seperti '
      'sebelumnya', (tester) async {
    await pumpDialog(tester, const Size(1440, 900));

    final materialSize = tester.getSize(find
        .descendant(
          of: find.byType(Dialog),
          matching: find.byType(Material),
        )
        .first);
    expect(materialSize.width, lessThan(600),
        reason: 'Popup Edit Profil harus tetap terbatas lebarnya, bukan '
            'melebar penuh mengikuti layar desktop.');
    expectNoOverflow(tester);
  });

  testWidgets('pilih Jenis Kelamin menandai chip terpilih', (tester) async {
    await pumpDialog(tester, const Size(390, 844));

    await tester.tap(find.text('Perempuan'));
    await tester.pump();

    final chip = tester.widget<ChoiceChip>(find.ancestor(
      of: find.text('Perempuan'),
      matching: find.byType(ChoiceChip),
    ));
    expect(chip.selected, isTrue);
    expectNoOverflow(tester);
  });

  testWidgets(
      'nomor telepon menolak huruf - hanya digit yang benar-benar '
      'masuk ke field', (tester) async {
    await pumpDialog(tester, const Size(390, 844));

    // Field telepon dicari lewat Column yang membungkus label "Nomor
    // Telepon" (lihat LabeledTextformfield - label & field-nya satu
    // Column), supaya tidak tertukar dengan field lain (Nama Lengkap dst.).
    final phoneFieldFinder = find.descendant(
      of: find
          .ancestor(
            of: find.text('Nomor Telepon'),
            matching: find.byType(Column),
          )
          .first,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(phoneFieldFinder, 'abc123xyz456');
    await tester.pump();

    final field = tester.widget<TextFormField>(phoneFieldFinder);
    expect(field.controller!.text, '123456',
        reason: 'Huruf harus ditolak inputFormatters - cuma digit yang '
            'boleh masuk ke field nomor telepon.');
  });

  testWidgets(
      'nama kosong menampilkan error validasi dan menahan Simpan - '
      'sebelumnya field ini tidak dibungkus Form sama sekali jadi bisa '
      'tersimpan kosong', (tester) async {
    await pumpDialog(tester, const Size(390, 844));

    // WidgetTextformfield (bukan LabeledTextformfield seperti field lain)
    // adalah satu-satunya di form ini - dipakai khusus untuk Nama Lengkap.
    final nameFieldFinder = find.descendant(
      of: find.byType(WidgetTextformfield),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(nameFieldFinder, '');
    await tester.tap(find.text('Simpan'));
    await tester.pump();

    // WidgetTextformfield mengecek "mandatory" (string kosong) duluan
    // sebelum validator custom - keduanya sama-sama baru pernah terpanggil
    // sekarang lewat Form.validate(), jadi pesan manapun yang muncul sudah
    // cukup membuktikan validasinya benar-benar berjalan.
    expect(find.text('Field masih kosong'), findsOneWidget);

    // Nama 1 huruf (tidak kosong, jadi lolos cek "mandatory") tetap harus
    // ditolak validator custom panjang minimal.
    await tester.enterText(nameFieldFinder, 'A');
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Nama minimal 2 karakter'), findsOneWidget);
  });
}

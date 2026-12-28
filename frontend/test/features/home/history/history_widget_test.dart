import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/history_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

class MockHistoryBloc extends MockBloc<HistoryEvent, HistoryState>
    implements HistoryBloc {}

void main() {
  late MockHistoryBloc historyBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    historyBloc = MockHistoryBloc();
    whenListen(
      historyBloc,
      const Stream<HistoryState>.empty(),
      initialState: const HistoryState(),
    );
  });

  tearDown(() async {
    await historyBloc.close();
    unregisterThemeCubit();
    unregisterNotificationPrefsCubit();
    unregisterHeaderWidgetUseCaseStubs();
  });

  testWidgets(
      'mobile menampilkan konten yang sama dengan desktop (pencarian/filter/'
      'daftar trip), bukan dashboard statistik terpisah', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1400);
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
            body: BlocProvider<HistoryBloc>.value(
              value: historyBloc,
              child: const HistoryWidget(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Judul & isi sama seperti versi desktop (lihat
    // desktop_history_dashboard_test.dart: "Riwayat Perjalanan").
    expect(find.text('Riwayat Perjalanan'), findsOneWidget);
    // Kotak pencarian di header (AppHeaderBar) dihapus dari 7 menu utama
    // atas permintaan langsung - tab ini sekarang cuma menyaring lewat
    // filter chip (periode/kendaraan/urutan), bukan teks bebas lagi.
    expect(find.text('Semua periode'), findsOneWidget);
    expect(find.text('Semua Kendaraan'), findsOneWidget);
    // Header bersama (lonceng notifikasi + avatar profil) yang sebelumnya
    // hilang di tab ini harus ada, sama seperti tab lain.
    expect(find.byIcon(AppIcons.bell), findsOneWidget);
    // Konten dashboard-statistik lama TIDAK boleh ada lagi di tab ini.
    expect(find.text('Skor Eco Rata-rata'), findsNothing);
    expectNoOverflow(tester);
  });
}

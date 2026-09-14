import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/constants/network_conts.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/utils/common_utils.dart';
import 'package:smart_emission_tracker/core/constants/common_constants.dart';
import 'package:smart_emission_tracker/core/widgets/cached_image_network.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_header_button.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  const user = {
    'id': 1,
    'name': 'Ilham',
    'user_name': 'ilham',
    'email': 'ilham@example.com'
  };

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    sl.registerSingleton<ProfileRefreshController>(ProfileRefreshController());
    FlutterSecureStorage.setMockInitialValues({
      CommonConstants.userData:
          jsonEncode({...user, 'photo': '/storage/users/old.png'}),
    });
  });

  tearDown(() {
    sl<ProfileRefreshController>().dispose();
    sl.unregister<ProfileRefreshController>();
    unregisterThemeCubit();
  });

  testWidgets(
      'header loads relative profile photo from backend and updates without rebuilding the page',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LocaleCubit>.value(
        value: sl<LocaleCubit>(),
        child: Scaffold(
            body: ProfileHeaderButton(
          onProfileTap: () {},
          onHistoryTap: () {},
          onVehiclesTap: () {},
        )),
      ),
    ));
    await tester.pump();

    expect(
        tester
            .widget<WidgetNetworkImage>(find.byType(WidgetNetworkImage))
            .imageUrl,
        '${NetworkConsts.baseUrlStorage}/api/media/users/old.png');

    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.userData,
      value: jsonEncode({...user, 'photo': '/storage/users/new.png'}),
    );
    sl<ProfileRefreshController>().bump();
    await tester.pump();

    expect(
        tester
            .widget<WidgetNetworkImage>(find.byType(WidgetNetworkImage))
            .imageUrl,
        '${NetworkConsts.baseUrlStorage}/api/media/users/new.png');
  });
}

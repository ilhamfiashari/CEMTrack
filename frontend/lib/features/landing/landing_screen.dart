import 'dart:async';

import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/widgets/header_quick_preferences.dart';
import 'widgets/landing_item_widget.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _controller = PageController(initialPage: 0, keepPage: true);
  int _page = 0;
  bool _navigating = false;
  bool _precachedLoginHero = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onPageScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precachedLoginHero) {
      _precachedLoginHero = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _precacheLoginHero();
      });
    }
  }

  void _precacheLoginHero() {
    final media = MediaQuery.of(context);
    final logicalWidth = media.size.width > 0 ? media.size.width : 480.0;
    final cacheWidth = (logicalWidth * media.devicePixelRatio)
        .round()
        .clamp(720, 1440);
    final atmosphere = AtmosphereScope.maybeOf(context);
    final hour = DateTime.now().hour;
    final isNight = atmosphere != null
        ? atmosphere.conditions.night
        : (hour < 6 || hour >= 18);
    final asset = isNight
        ? AuthLandscapeGeometry.nightAsset
        : AuthLandscapeGeometry.dayAsset;
    // Pre-decode the login background at exact viewport width while the user
    // reads onboarding slides, so tapping "Mulai Sekarang" opens Login
    // instantaneously with zero decode jank.
    unawaited(
      precacheImage(
        ResizeImage.resizeIfNeeded(cacheWidth, null, AssetImage(asset)),
        context,
      ).catchError((Object _) {}),
    );
  }

  void _onPageScroll() {
    final page = _controller.page?.round();
    if (page != null && page != _page && mounted) {
      setState(() => _page = page);
    }
  }

  void _startNow() {
    if (_navigating) return;
    _navigating = true;
    SplashBloc.markOnboardingCompleted();
    // Persist onboarding completion asynchronously so Android Keystore
    // encryption never stalls the button tap before navigating to Login.
    unawaited(
      CommonUtils.writeToSecureStorage(
        key: CommonConstants.isInit,
        value: 'true',
      ).catchError((Object _) {}),
    );
    context.go(Routes.login);
  }

  @override
  void dispose() {
    _controller.removeListener(_onPageScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 56),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    HeaderThemeModeButton(),
                    SizedBox(width: 4),
                    HeaderLanguageButton(),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  children: const [
                    LandingItemWidget(
                      index: 1,
                      title: 'Pantau Emisi Kendaraan Secara',
                      primaryTitle: 'Real-time',
                      subtitle:
                          'Lacak emisi kendaraan Anda setiap saat dan ketahui dampaknya terhadap lingkungan',
                    ),
                    LandingItemWidget(
                      index: 2,
                      title: 'Pahami &',
                      primaryTitle: 'Kurangi Emisi',
                      subtitle:
                          'Dapatkan insight dan tips untuk membantu Anda mengurangi jejak karbon dengan lebih mudah',
                    ),
                    LandingItemWidget(
                      index: 3,
                      title: 'Riwayat & Laporan',
                      primaryTitle: 'Lengkap',
                      subtitle:
                          'Lihat riwayat emisi dan laporan detail untuk kendaraan anda dalam berbagai periode',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 56),
              SmoothPageIndicator(
                controller: _controller,
                count: 3,
                effect: ExpandingDotsEffect(
                  dotColor: ThemeCubit.isDarkActive
                      ? Colors.white24
                      : Colors.grey.shade300,
                  activeDotColor: kPrimaryColor,
                ),
              ),
              Visibility(
                visible: _page == 2,
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, top: 32, right: 24),
                  child: WidgetElevatedButton(
                    label: 'Mulai Sekarang',
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onPressed: _startNow,
                    labelStyle: styleTextWhite(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

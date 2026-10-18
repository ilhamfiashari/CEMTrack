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

  @override
  void initState() {
    _controller.addListener(
      () {
        final page = _controller.page?.toInt();
        _page = page ?? 0;

        if (page != null && page == 2) {
          setState(() {});
        }
      },
    );
    super.initState();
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
                        horizontal: 16, vertical: 12),
                    onPressed: () async {
                      await CommonUtils.writeToSecureStorage(
                          key: CommonConstants.isInit, value: 'true');

                      if (context.mounted) {
                        context.go(Routes.login);
                      }
                    },
                    labelStyle: styleTextWhite(),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

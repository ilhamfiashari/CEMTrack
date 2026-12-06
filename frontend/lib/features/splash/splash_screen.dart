import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';

import 'bloc/splash_bloc.dart';
import 'bloc/splash_event.dart';
import 'bloc/splash_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SplashBloc>().add(const SplashEvent.checkIsLogin());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          state.when(
            initial: () {},
            firstOpenApp: () {
              context.go(Routes.landing);
            },
            loggedIn: (role) {
              if (role == 'admin' || role == 'superadmin') {
                context.go(Routes.adminHome);
              } else {
                context.go(Routes.home);
              }
            },
            notLoggedIn: () {
              context.go(Routes.login);
            },
          );
        },
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => LanguageBottomSheet.show(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(38),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white70),
                      ),
                      child: const Icon(Icons.language_rounded,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    // const BgWidgets(),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppLogo(
                          width: 120,
                          cacheWidth:
                              (120 * MediaQuery.of(context).devicePixelRatio)
                                  .round(),
                        ),
                        const SizedBox(
                          height: 16,
                          width: double.infinity,
                        ),
                        Text(
                          'Smart Emission Tracker',
                          style: styleTextWhite(
                              weight: FontWeight.w700, fontSize: 18),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.splashSubtitle,
                          style: styleTextWhite(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_device_hints_stub.dart'
    if (dart.library.js_interop) 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_device_hints_web.dart'
    as device;
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';

import 'bloc/splash_bloc.dart';
import 'bloc/splash_event.dart';
import 'bloc/splash_state.dart';

/// The first page of the app: the lake of the login page with a boat crossing
/// it and the logo in a glass lens. `web/index.html` draws the same picture
/// while the engine loads, so on the web this page never waits.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// How long the picture stays at least in the installed app.
  static const minimumStay = Duration(milliseconds: 900);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final Stopwatch _shown = Stopwatch()..start();
  final AtmosphereConditions _conditions = AtmosphereConditions(
    now: DateTime.now(),
  );
  Timer? _leave;

  @override
  void initState() {
    super.initState();
    context.read<SplashBloc>().add(const SplashEvent.checkIsLogin());
  }

  @override
  void dispose() {
    _leave?.cancel();
    super.dispose();
  }

  void _open(String route) {
    final left = kIsWeb || MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SplashScreen.minimumStay - _shown.elapsed;
    if (left <= Duration.zero) {
      context.go(route);
      return;
    }
    _leave?.cancel();
    _leave = Timer(left, () {
      if (mounted) context.go(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    final night = _conditions.night;

    return Scaffold(
      backgroundColor: night
          ? const Color(0xFF0B1B34)
          : const Color(0xFFBFE0F5),
      body: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          state.when(
            initial: () {},
            firstOpenApp: () => _open(Routes.landing),
            loggedIn: (role) => _open(
              role == 'admin' || role == 'superadmin'
                  ? Routes.adminHome
                  : Routes.home,
            ),
            notLoggedIn: () => _open(Routes.login),
          );
        },
        child: _SplashPicture(conditions: _conditions),
      ),
    );
  }
}

class _SplashPicture extends StatelessWidget {
  const _SplashPicture({required this.conditions});

  final AtmosphereConditions conditions;

  static const _plate = Size(1555, 1011);

  @override
  Widget build(BuildContext context) {
    final night = conditions.night;
    final still = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final portrait = size.aspectRatio < .75;
        // The living scene brings its own fleet.
        final quiet =
            AuthSkyBackdrop.onPhone || device.preferStaticScene || still;
        final alignment = portrait
            ? const Alignment(-.07, 0)
            : Alignment.center;
        // The same cover fit as the photograph, to float the boat on it.
        final scale = math.max(
          size.width / _plate.width,
          size.height / _plate.height,
        );
        final plate = alignment.inscribe(_plate * scale, Offset.zero & size);
        final boatWidth = 146 * scale;
        final waterline =
            plate.topLeft + Offset(portrait ? 640 : 590, 752) * scale;
        final boat = Rect.fromLTWH(
          waterline.dx,
          waterline.dy - boatWidth * 304 / 256,
          boatWidth,
          boatWidth * 2,
        );

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutCubic,
          builder: (context, value, scene) => Stack(
            fit: StackFit.expand,
            children: [
              Transform.scale(scale: 1.05 - .05 * value, child: scene),
              Positioned(
                top: size.height * (portrait ? .14 : .18),
                left: portrait ? 0 : size.width * .10,
                width: portrait ? size.width : size.width * .40,
                child: Opacity(
                  opacity: (value * 1.8).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 22 * (1 - value)),
                    child: _SplashBrand(night: night, reveal: value),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + 12,
                right: 16,
                child: _LanguageButton(night: night),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AuthSkyBackdrop(
                photographic: true,
                // The boat below is the one that sails here.
                picture: false,
                alignment: alignment,
                conditions: conditions,
              ),
              if (quiet)
                Positioned.fromRect(
                  rect: boat,
                  child: _SplashBoat(night: night, still: still),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// One rendered view of the sailing boat with its reflection, swaying once.
class _SplashBoat extends StatelessWidget {
  const _SplashBoat({required this.night, required this.still});

  final bool night;
  final bool still;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 2400),
      curve: Curves.easeOutSine,
      builder: (context, value, boat) => Transform.translate(
        offset: Offset(18 * value, 0),
        child: Transform.rotate(
          angle: math.sin(value * math.pi) * .012,
          // The waterline of the picture.
          alignment: const Alignment(0, 304 / 256 - 1),
          child: boat,
        ),
      ),
      child: Image.asset(
        'assets/images/boat_sail_still.webp',
        fit: BoxFit.fill,
        excludeFromSemantics: true,
        color: night ? const Color(0xFF576B99) : null,
        colorBlendMode: BlendMode.modulate,
      ),
    );
  }
}

class _SplashBrand extends StatelessWidget {
  const _SplashBrand({required this.night, required this.reveal});

  final bool night;
  final double reveal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = CemTrackColors.ink(night ? Brightness.dark : Brightness.light);
    final glow = night ? const Color(0xB3061226) : const Color(0xCCFFFFFF);
    final shadows = [Shadow(color: glow, blurRadius: 12)];

    return Column(
      children: [
        const CemTrackEmblem(size: CemTrackEmblem.splashSize),
        const SizedBox(height: 20),
        CemTrackWordmark(
          fontSize: 40,
          brightness: night ? Brightness.dark : Brightness.light,
          shadows: shadows,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            l10n.splashSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              shadows: shadows,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ExcludeSemantics(
          child: Container(
            width: 168,
            height: 5,
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: night ? const Color(0x33D6E8FF) : const Color(0x2E0C3A5C),
            ),
            child: FractionallySizedBox(
              widthFactor: reveal,
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF35B558), Color(0xFF18A3B4)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.night});

  final bool night;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: night ? const Color(0xCC16263F) : const Color(0xE6FFFFFF),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => LanguageDialog.show(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Icon(
            Icons.language_rounded,
            size: 20,
            color: night ? const Color(0xFFF2F7FF) : const Color(0xFF17325F),
          ),
        ),
      ),
    );
  }
}

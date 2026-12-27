import 'dart:async';

import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_shell.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Layar pertama saat aplikasi baru dipasang: apa gunanya CEMTrack, dalam
/// satu halaman tanpa perlu digeser.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool _navigating = false;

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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AuthShell.wideBreakpoint;
    final points = [
      (l10n.landingMeasureTitle, l10n.landingMeasureText),
      (l10n.landingReduceTitle, l10n.landingReduceText),
      (l10n.landingHistoryTitle, l10n.landingHistoryText),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AuthShell(
        title: l10n.landingTitle,
        lead: l10n.landingLead,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (wide)
              Text(
                l10n.landingHeading,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 24,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              )
            else
              Text(
                l10n.landingLead,
                style: TextStyle(color: p.ink, fontSize: 16, height: 1.5),
              ),
            const SizedBox(height: 12),
            for (final (i, point) in points.indexed) ...[
              if (i > 0) const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point.$1,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 15.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      point.$2,
                      style: TextStyle(
                        color: p.inkSoft,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('landing-start'),
              onPressed: _startNow,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
              child: Text(l10n.landingStart),
            ),
          ],
        ),
      ),
    );
  }
}

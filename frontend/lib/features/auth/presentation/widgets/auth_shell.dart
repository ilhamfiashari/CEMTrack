import 'package:smart_emission_tracker/imports.dart';

import 'auth_stage.dart';
import 'living_landscape.dart';

/// One page a visitor sees before signing in: a form in a card in front of a
/// landscape.
///
/// The landscape, the header and the card itself belong to [AuthStage], which
/// the router keeps in place while the pages inside it change. A page on its
/// own (maintenance, tests) brings its own stage.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.lead,
    required this.child,
    this.scene = AuthLandscapeScene.roadside,
    this.showApkDownload = false,
    this.foreground,
  });

  /// Two short lines over the sky, and one sentence under them (wide only).
  final String title;
  final String lead;
  final AuthLandscapeScene scene;
  final bool showApkDownload;

  /// Stands in the landscape beside the card.
  final Widget? foreground;

  /// The form.
  final Widget child;

  static const double wideBreakpoint = 1000;

  @override
  Widget build(BuildContext context) {
    final scenery = AuthScenery(
      title: title,
      lead: lead,
      scene: scene,
      showApkDownload: showApkDownload,
      foreground: foreground,
    );
    final page = AuthStagePage(scenery: scenery, child: child);
    return AuthStage.isAround(context)
        ? page
        : AuthStage(initial: scenery, child: page);
  }
}

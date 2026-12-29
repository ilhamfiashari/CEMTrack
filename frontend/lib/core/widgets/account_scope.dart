import 'package:flutter/widgets.dart';

/// Where the account menu at the top right of every tab leads. The shell of
/// the user app and that of the admin console each put one around their tabs.
class AccountScope extends InheritedWidget {
  const AccountScope({
    super.key,
    required this.onProfile,
    required this.onSettings,
    required super.child,
  });

  final VoidCallback onProfile;
  final VoidCallback onSettings;

  /// From this width on the sidebar lists the profile and the settings.
  static const sidebarWidth = 1024.0;

  static AccountScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>();

  /// Whether [context] is in a window with the sidebar.
  static bool hasSidebar(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= sidebarWidth;

  @override
  bool updateShouldNotify(AccountScope oldWidget) => false;
}

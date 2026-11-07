import 'dart:async';

import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';
import 'package:smart_emission_tracker/core/web/reload_page.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_language_button.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/cemtrack_brand.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/maintenance/presentation/widgets/maintenance_scene.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Layar yang dilihat pengguna biasa selama mode maintenance.
///
/// Murni tampilan: pemblokiran yang sesungguhnya dilakukan server (503) dan
/// penjaga rute. Status dipoll oleh [MaintenanceController]; begitu maintenance
/// berakhir, penjaga rute otomatis memindahkan pengguna dari layar ini, dan
/// di web halaman dimuat ulang agar versi terbaru ikut terpakai.
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key, this.controller});

  /// Hanya untuk pengujian; produksi memakai instance dari service locator.
  final MaintenanceController? controller;

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  late final MaintenanceController _controller =
      widget.controller ?? sl<MaintenanceController>();
  Timer? _tick;
  bool _wasActive = true;

  @override
  void initState() {
    super.initState();
    _wasActive = _controller.isActive;
    _controller.addListener(_onChanged);
    // Hitung mundur per detik; ringan karena hanya membangun ulang teks/progres.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    // Layar dibuka -> periksa segera supaya angkanya segar. Ditunda sampai
    // frame ini selesai: refresh() memberi tahu pendengar (router, dll.)
    // secara sinkron, dan itu tidak boleh terjadi di tengah fase build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.refresh();
    });
  }

  void _onChanged() {
    if (!mounted) return;
    if (_wasActive && !_controller.isActive) {
      // Maintenance selesai: penjaga rute memindahkan layar; di web kita
      // muat ulang agar kode terbaru terpakai.
      reloadPage();
    }
    _wasActive = _controller.isActive;
    setState(() {});
  }

  @override
  void dispose() {
    _tick?.cancel();
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  Future<void> _goAdminLogin() async {
    if (sl.isRegistered<AuthSession>() && sl<AuthSession>().isLoggedIn) {
      await sl<AuthSession>().signOut();
    }
    if (!mounted) return;
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 1200;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF081426)
          : const Color(0xFFF9FCFF),
      body: Stack(
        children: [
          const Positioned.fill(
            child: AuthSkyBackdrop(scene: AuthLandscapeScene.ecoCity),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: wide ? Alignment.centerLeft : Alignment.topCenter,
                  end: wide ? Alignment.centerRight : Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          const Color(0xF0081426),
                          wide
                              ? const Color(0x55081426)
                              : const Color(0xED081426),
                          const Color(0x33081426),
                        ]
                      : [
                          const Color(0xFAFFFFFF),
                          wide
                              ? const Color(0x99FFFFFF)
                              : const Color(0xEFFFFFFF),
                          const Color(0x10F9FCFF),
                        ],
                  stops: wide ? const [0, .37, .72] : const [0, .32, .68],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => c.maxWidth >= 1200
                  ? _Desktop(
                      controller: _controller,
                      constraints: c,
                      onAdminLogin: _goAdminLogin,
                    )
                  : _Mobile(
                      controller: _controller,
                      onAdminLogin: _goAdminLogin,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ layout

class _Desktop extends StatelessWidget {
  const _Desktop({
    required this.controller,
    required this.constraints,
    required this.onAdminLogin,
  });

  final MaintenanceController controller;
  final BoxConstraints constraints;
  final VoidCallback onAdminLogin;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compact = constraints.maxHeight < 820;
    return Padding(
      padding: EdgeInsets.fromLTRB(56, 24, 56, compact ? 16 : 28),
      child: Column(
        children: [
          const _TopBar(),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 10,
                  child: SingleChildScrollView(
                    child: LayoutBuilder(
                      builder: (context, storyConstraints) => _Story(
                        compact: compact,
                        isDark: isDark,
                        maxTitleSize: storyConstraints.maxWidth / 6.8,
                      ),
                    ),
                  ),
                ),
                Expanded(flex: 10, child: MaintenanceScene(isDark: isDark)),
                const SizedBox(width: 16),
                SizedBox(
                  width: constraints.maxWidth < 1380 ? 390 : 430,
                  child: SingleChildScrollView(
                    child: _StatusCard(
                      controller: controller,
                      onAdminLogin: onAdminLogin,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _StatusStrip(controller: controller),
        ],
      ),
    );
  }
}

class _Mobile extends StatelessWidget {
  const _Mobile({required this.controller, required this.onAdminLogin});

  final MaintenanceController controller;
  final VoidCallback onAdminLogin;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _TopBar(compact: true),
              const SizedBox(height: 18),
              _Story(compact: true, isDark: isDark, showFeatures: false),
              SizedBox(
                height: MediaQuery.sizeOf(context).width < 600 ? 300 : 380,
                width: double.infinity,
                child: MaintenanceScene(isDark: isDark),
              ),
              const SizedBox(height: 8),
              _StatusCard(controller: controller, onAdminLogin: onAdminLogin),
              const SizedBox(height: 14),
              _StatusStrip(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    // Mode tampilan & bahasa tetap ada; tombol unduh APK sengaja TIDAK
    // ditampilkan (unduhan ditutup server selama maintenance).
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 10,
        spacing: 12,
        children: [
          CemTrackBrand(compact: compact),
          AuthDisplayControls(showWeather: true, compact: compact),
        ],
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({
    required this.compact,
    required this.isDark,
    this.showFeatures = true,
    this.maxTitleSize = 64,
  });

  final bool compact;
  final bool isDark;
  final bool showFeatures;
  final double maxTitleSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = isDark ? const Color(0xFFF4F7FF) : const Color(0xFF071B45);
    final body = isDark ? const Color(0xFFC5D2E8) : const Color(0xFF1A315F);
    final titleSize = compact ? 40.0 : maxTitleSize.clamp(40.0, 64.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color:
                const Color(0xFF3FAE5A).withValues(alpha: isDark ? .22 : .14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.settings, size: 18, color: Color(0xFF2E9E4D)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(l10n.maintenanceBadge,
                    style: const TextStyle(
                        color: Color(0xFF2E9E4D), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 14 : 22),
        Text(l10n.maintenanceTitleLine1,
            style: TextStyle(
                fontSize: titleSize,
                height: 1.02,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
                color: ink)),
        Text(l10n.maintenanceTitleLine2,
            style: TextStyle(
                fontSize: titleSize,
                height: 1.02,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
                color: const Color(0xFF2E9E4D))),
        SizedBox(height: compact ? 10 : 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(l10n.maintenanceIntro,
              style: TextStyle(
                  fontSize: compact ? 15 : 17, height: 1.5, color: body)),
        ),
        if (showFeatures) ...[
          SizedBox(height: compact ? 14 : 26),
          _Feature(
              icon: Icons.storage_rounded,
              color: const Color(0xFF4F7BEA),
              title: l10n.maintenanceFeatureServerTitle,
              desc: l10n.maintenanceFeatureServerDesc),
          _Feature(
              icon: Icons.verified_user_rounded,
              color: const Color(0xFF2E9E4D),
              title: l10n.maintenanceFeatureSecurityTitle,
              desc: l10n.maintenanceFeatureSecurityDesc),
          _Feature(
              icon: Icons.build_rounded,
              color: const Color(0xFF7A5CE6),
              title: l10n.maintenanceFeatureFixesTitle,
              desc: l10n.maintenanceFeatureFixesDesc),
        ],
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: color.withValues(alpha: .14)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color:
                            isDark ? Colors.white : const Color(0xFF0C214C))),
                Text(desc,
                    style: TextStyle(
                        color: isDark
                            ? const Color(0xFFAFC0DB)
                            : const Color(0xFF4B5E86))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ kartu status

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.controller, required this.onAdminLogin});

  final MaintenanceController controller;
  final VoidCallback onAdminLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? const Color(0xFFF4F7FF) : const Color(0xFF071B45);
    final muted = isDark ? const Color(0xFFB8C7DE) : const Color(0xFF35466C);
    final status = controller.status;
    final now = controller.now;
    final remaining = status.remaining(now);
    final progress = status.progress(now);

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xF216263F)
            : Colors.white.withValues(alpha: .96),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
            color: isDark ? const Color(0xFF354965) : const Color(0xFFE2EBF5)),
        boxShadow: [
          BoxShadow(
              color: isDark ? const Color(0x66000000) : const Color(0x1A3B6E9E),
              blurRadius: 40,
              offset: const Offset(0, 18)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF4F7BEA).withValues(alpha: .14)),
            child:
                const Icon(Icons.settings, color: Color(0xFF4F7BEA), size: 28),
          ),
          const SizedBox(height: 14),
          Text('${l10n.maintenanceTitleLine1} ${l10n.maintenanceTitleLine2}',
              style: TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 8),
          Text(l10n.maintenanceIntro,
              style: TextStyle(fontSize: 15, height: 1.45, color: muted)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: isDark
                      ? const Color(0xFF354965)
                      : const Color(0xFFE2EBF5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, color: ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(
                            text: '${l10n.maintenanceEstimateLabel}: ',
                            style: TextStyle(color: muted)),
                        TextSpan(
                            text: _remainingText(l10n, remaining),
                            style: const TextStyle(
                                color: Color(0xFF2F6BEA),
                                fontWeight: FontWeight.w800)),
                      ])),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _ProgressBar(value: progress)),
                    if (progress != null) ...[
                      const SizedBox(width: 10),
                      Text('${(progress * 100).floor()}%',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: muted)),
                    ],
                  ],
                ),
                if (status.startsAt != null || status.endsAt != null) ...[
                  const SizedBox(height: 14),
                  if (status.startsAt != null)
                    _TimeRow(
                        label: l10n.maintenanceStartedAt,
                        value: _formatTime(context, status.startsAt!)),
                  if (status.endsAt != null)
                    _TimeRow(
                        label: l10n.maintenanceEndsAt,
                        value: _formatTime(context, status.endsAt!)),
                ],
                if (status.message != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F7BEA).withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.maintenanceTeamNote,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: muted)),
                        const SizedBox(height: 2),
                        // Teks polos (bukan HTML) - pesan berasal dari admin.
                        Text(status.message!, style: TextStyle(color: ink)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 190,
                height: 50,
                child: FilledButton.icon(
                  key: const ValueKey('maintenance-retry'),
                  onPressed:
                      controller.isRefreshing ? null : controller.refresh,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4F6FF0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: controller.isRefreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.refresh_rounded),
                  label: Text(controller.isRefreshing
                      ? l10n.maintenanceChecking
                      : l10n.maintenanceRetry),
                ),
              ),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  key: const ValueKey('maintenance-admin-login'),
                  onPressed: onAdminLogin,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2F6BEA),
                    side: const BorderSide(color: Color(0xFF9DB6F2)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(l10n.maintenanceAdminLogin),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(l10n.maintenanceThanks,
                style: TextStyle(fontSize: 13, color: muted)),
          ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB8C7DE)
                        : const Color(0xFF5A6C92))),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0C214C))),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  /// null = durasi tidak diketahui -> bilah tak-tentu (tidak mengarang persen).
  final double? value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final track = isDark ? const Color(0xFF263A5A) : const Color(0xFFE6ECF6);
    if (value == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          minHeight: 10,
          backgroundColor: track,
          color: const Color(0xFF4F7BEA),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        key: const ValueKey('maintenance-progress-track'),
        height: 10,
        color: track,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          key: const ValueKey('maintenance-progress-fill'),
          widthFactor: value!.clamp(0.02, 1.0),
          heightFactor: 1,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF4F7BEA), Color(0xFF7A5CE6)]),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.controller});

  final MaintenanceController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checked = controller.lastCheckedAt;
    final time = checked == null
        ? '--:--:--'
        : '${checked.hour.toString().padLeft(2, '0')}:'
              '${checked.minute.toString().padLeft(2, '0')}:'
              '${checked.second.toString().padLeft(2, '0')}';

    Widget item(IconData icon, Color color, String title, String value) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0C214C),
                ),
              ),
              Text(value, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ],
    );

    final reachable = controller.isReachable;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xE016263F)
            : Colors.white.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFE2EBF5),
        ),
      ),
      child: Wrap(
        spacing: 28,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        children: [
          item(
            reachable ? Icons.dns_rounded : Icons.cloud_off_rounded,
            reachable ? const Color(0xFF2E9E4D) : const Color(0xFFE0833A),
            l10n.maintenanceStatusServer,
            reachable
                ? l10n.maintenanceServerOnline
                : l10n.maintenanceServerOffline,
          ),
          item(
            Icons.autorenew_rounded,
            const Color(0xFF4F7BEA),
            l10n.maintenanceStatusAutoCheck,
            l10n.maintenanceEveryFifteenSeconds,
          ),
          item(
            Icons.schedule_rounded,
            const Color(0xFF7A5CE6),
            l10n.maintenanceStatusLastChecked,
            time,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- util teks

String _remainingText(AppLocalizations l10n, Duration? remaining) {
  if (remaining == null) return l10n.maintenanceRemainingUnknown;
  if (remaining.inSeconds < 60) return l10n.maintenanceRemainingSoon;
  final hours = remaining.inHours;
  final minutes = remaining.inMinutes % 60;
  if (hours == 0) return l10n.maintenanceRemainingM(minutes);
  return l10n.maintenanceRemainingHM(hours, minutes);
}

String _formatTime(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final tag = Localizations.localeOf(context).languageCode == 'id'
      ? 'id_ID'
      : 'en_US';
  try {
    return DateFormat('d MMM, HH:mm', tag).format(local);
  } catch (_) {
    // Data locale belum diinisialisasi (mis. di widget test): tampilkan polos.
    return DateFormat('yyyy-MM-dd HH:mm').format(local);
  }
}

/// Dipakai pengujian untuk memastikan teks sisa waktu.
@visibleForTesting
String maintenanceRemainingTextForTest(
  AppLocalizations l10n,
  MaintenanceStatus s,
  DateTime now,
) => _remainingText(l10n, s.remaining(now));

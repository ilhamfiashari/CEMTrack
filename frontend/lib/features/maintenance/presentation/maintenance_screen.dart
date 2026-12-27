import 'dart:async';

import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';
import 'package:smart_emission_tracker/core/web/reload_page.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_shell.dart';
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
    final l10n = AppLocalizations.of(context)!;
    // Tombol unduh APK sengaja tidak ada: unduhan ditutup selama maintenance.
    return Scaffold(
      body: AuthShell(
        title: l10n.maintenanceTitle,
        lead: l10n.maintenanceIntro,
        scene: AuthLandscapeScene.ecoCity,
        foreground: MaintenanceScene(
          isDark: Theme.of(context).brightness == Brightness.dark,
        ),
        child: _Status(controller: _controller, onAdminLogin: _goAdminLogin),
      ),
    );
  }
}

/// Sisa waktu, progres, jadwal, dan catatan dari tim.
class _Status extends StatelessWidget {
  const _Status({required this.controller, required this.onAdminLogin});

  final MaintenanceController controller;
  final VoidCallback onAdminLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final status = controller.status;
    final now = controller.now;
    final progress = status.progress(now);
    final checked = controller.lastCheckedAt;
    final refreshing = controller.isRefreshing;
    final wide = MediaQuery.sizeOf(context).width >= AuthShell.wideBreakpoint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.maintenanceBadge,
          style: TextStyle(
            color: p.ink,
            fontSize: 24,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          wide ? l10n.maintenanceThanks : l10n.maintenanceIntro,
          style: TextStyle(color: p.inkSoft, fontSize: 14.5, height: 1.5),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.maintenanceEstimateLabel,
          style: TextStyle(
            color: p.inkSoft,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                _remainingText(l10n, status.remaining(now)),
                style: TextStyle(
                  color: p.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.4,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ),
            if (progress != null)
              Text(
                '${(progress * 100).floor()}%',
                style: TextStyle(
                  color: p.inkSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppPalette.figures,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _ProgressBar(value: progress),
        if (status.startsAt != null || status.endsAt != null) ...[
          const SizedBox(height: 14),
          AppDetailList(
            items: {
              if (status.startsAt != null)
                l10n.maintenanceStartedAt: _formatTime(
                  context,
                  status.startsAt!,
                ),
              if (status.endsAt != null)
                l10n.maintenanceEndsAt: _formatTime(context, status.endsAt!),
            },
          ),
        ],
        if (status.message != null) ...[
          const SizedBox(height: 18),
          Text(
            l10n.maintenanceTeamNote,
            style: TextStyle(
              color: p.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          // Teks polos (bukan HTML): pesan berasal dari admin.
          Text(
            status.message!,
            style: TextStyle(color: p.ink, fontSize: 14.5, height: 1.5),
          ),
        ],
        if (!controller.isReachable) ...[
          const SizedBox(height: 18),
          AppNotice(
            icon: Icons.cloud_off_rounded,
            text: l10n.maintenanceServerUnreachable,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          key: const ValueKey('maintenance-retry'),
          onPressed: refreshing ? null : controller.refresh,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(
            refreshing ? l10n.maintenanceChecking : l10n.maintenanceRetry,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const ValueKey('maintenance-admin-login'),
          onPressed: onAdminLogin,
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          child: Text(l10n.maintenanceAdminLogin),
        ),
        if (checked != null) ...[
          const SizedBox(height: 18),
          Text(
            l10n.maintenanceAutoCheck(DateFormat('HH:mm:ss').format(checked)),
            style: TextStyle(
              color: p.inkFaint,
              fontSize: 13,
              height: 1.5,
              fontFeatures: AppPalette.figures,
            ),
          ),
        ],
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  /// null = durasi tidak diketahui -> bilah tak-tentu (tidak mengarang persen).
  final double? value;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final value = this.value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: value == null
          ? LinearProgressIndicator(
              minHeight: 8,
              backgroundColor: p.sunken,
              color: p.accent,
            )
          : Container(
              key: const ValueKey('maintenance-progress-track'),
              height: 8,
              color: p.sunken,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                key: const ValueKey('maintenance-progress-fill'),
                widthFactor: value.clamp(.02, 1),
                heightFactor: 1,
                child: DecoratedBox(decoration: BoxDecoration(color: p.accent)),
              ),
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

import '../../../../../imports.dart';

/// Perjalanan yang baru saja tersimpan dan perlu ditunjuk di riwayat.
///
/// Satu objek per penyimpanan: daftar membandingkan identitasnya, sehingga
/// perjalanan berikutnya ditunjuk lagi walau id-nya tidak diketahui.
class SavedTrip {
  SavedTrip(this.id);

  /// Null bila server tidak mengirim id: yang ditunjuk baris teratas, yaitu
  /// perjalanan terbaru.
  final int? id;

  bool matches(int tripId, {required bool isFirst}) =>
      id == null ? isFirst : id == tripId;
}

/// Pemberitahuan di atas daftar bahwa pengukuran sudah tersimpan.
class SavedTripNoticeBar extends StatelessWidget {
  const SavedTripNoticeBar({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: p.accentTint,
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          border: Border.all(color: p.accent),
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: p.accent, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tripRecorded,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.tripSavedNoticeBody,
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.tripSavedNoticeDismiss,
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, size: 18, color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

/// Garis tepi yang berdenyut beberapa kali lalu menetap, di atas [child].
///
/// Digambar sebagai dekorasi depan sehingga tata letak baris tidak bergeser.
/// Baris juga digulir ke dalam pandangan saat pertama ditunjuk.
class SavedTripHighlight extends StatefulWidget {
  const SavedTripHighlight({
    super.key,
    required this.active,
    required this.child,
  });

  final bool active;
  final Widget child;

  static const pulses = 3;
  static const pulseDuration = Duration(milliseconds: 1100);

  @override
  State<SavedTripHighlight> createState() => _SavedTripHighlightState();
}

class _SavedTripHighlightState extends State<SavedTripHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: SavedTripHighlight.pulseDuration * SavedTripHighlight.pulses,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.active && !_started) _start();
  }

  @override
  void didUpdateWidget(covariant SavedTripHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _start();
    } else if (!widget.active && oldWidget.active) {
      _started = false;
      _pulse.reset();
    }
  }

  void _start() {
    _started = true;
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _pulse.value = 1;
    } else {
      _pulse.forward(from: 0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: .5,
        duration: still ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// 1 penuh di awal dan akhir tiap denyut, meredup di tengahnya.
  double get _strength {
    final phase = (_pulse.value * SavedTripHighlight.pulses) % 1;
    return 1 - .8 * (1 - (2 * phase - 1).abs());
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AnimatedBuilder(
      animation: _pulse,
      child: widget.child,
      builder: (context, child) {
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: widget.active
              ? BoxDecoration(
                  color: p.accent.withValues(alpha: .10 * _strength),
                  // Sama dengan sudut panel daftar, yang memotong isinya:
                  // sudut yang lebih tajam akan terpotong di baris teratas.
                  borderRadius: BorderRadius.circular(
                    AppPalette.panelRadius - 1,
                  ),
                  border: Border.all(
                    color: p.accent.withValues(alpha: _strength),
                    width: 2,
                  ),
                )
              : const BoxDecoration(),
          child: child,
        );
      },
    );
  }
}

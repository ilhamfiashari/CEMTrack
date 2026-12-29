import '../../../imports.dart';

/// Pemberitahuan di layar pengukuran selama lokasi tiruan terdeteksi.
class FakeGpsNotice extends StatelessWidget {
  const FakeGpsNotice({super.key, required this.measuring});

  /// Perjalanan sedang berjalan; titik palsunya tidak dihitung.
  final bool measuring;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: p.warningTint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.warning.withAlpha(90)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.warningFill, size: 20, color: p.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.fakeGpsTitle,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    measuring ? l10n.fakeGpsMeasuring : l10n.fakeGpsBlocked,
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

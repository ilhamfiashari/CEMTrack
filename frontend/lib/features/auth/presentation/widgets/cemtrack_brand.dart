import 'package:smart_emission_tracker/imports.dart';

/// Wordmark CEMTrack yang dipakai konsisten di seluruh halaman autentikasi.
class CemTrackBrand extends StatelessWidget {
  const CemTrackBrand({
    super.key,
    this.compact = false,
    this.centered = false,
  });

  final bool compact;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logoSize = compact ? 58.0 : 78.0;
    final wordmark = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CemTrackLogoMark(size: logoSize),
        SizedBox(width: compact ? 8 : 13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'CEM',
                    style: TextStyle(color: Color(0xFF24A51F)),
                  ),
                  TextSpan(
                    text: 'Track',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFF2F6FF)
                          : const Color(0xFF071B45),
                    ),
                  ),
                ],
              ),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: compact ? 25 : 32,
                height: 1,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: compact ? 10 : 14,
                  height: 1.5,
                  color: const Color(0xFF168A9B),
                ),
                const SizedBox(width: 5),
                Text(
                  'Carbon Emission Track',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFC5D2E8)
                        : const Color(0xFF17325F),
                    fontSize: compact ? 10 : 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  width: compact ? 10 : 14,
                  height: 1.5,
                  color: const Color(0xFF168A9B),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    final scalableWordmark = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: wordmark,
    );

    return centered ? Center(child: scalableWordmark) : scalableWordmark;
  }
}

/// Logo mark dengan ruang aman agar detail bawah tidak menempel atau terpotong.
class CemTrackLogoMark extends StatelessWidget {
  const CemTrackLogoMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      key: const ValueKey('cemtrack-logo-safe-area'),
      width: size,
      height: size,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: isDark
          ? EdgeInsets.all(size * .055)
          : EdgeInsets.fromLTRB(
              size * .01,
              size * .01,
              size * .01,
              size * .02,
            ),
      decoration: isDark
          ? BoxDecoration(
              color: const Color(0xFFF8FBFF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFB8E4D1)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x52000000),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            )
          : null,
      child: Image.asset(
        'assets/images/new_logo_safe.png',
        key: const ValueKey('cemtrack-logo-image'),
        fit: BoxFit.contain,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(128, 320),
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// Tagline autentikasi dengan latar kontras agar tetap terbaca di atas hero.
class AuthTagline extends StatelessWidget {
  const AuthTagline({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xEB16263F) : const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF40516D) : const Color(0xFFDDE9E3),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x42000000) : const Color(0x16304E65),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco_rounded, color: Color(0xFF1FA354), size: 23),
          const SizedBox(width: 9),
          Text(
            label,
            style: TextStyle(
              color: isDark ? const Color(0xFFD3DDF0) : const Color(0xFF3C4E6D),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

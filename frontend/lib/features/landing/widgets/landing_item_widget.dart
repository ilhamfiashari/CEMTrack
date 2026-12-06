import 'package:smart_emission_tracker/imports.dart';

class LandingItemWidget extends StatelessWidget {
  final int index;
  final String title;
  final String primaryTitle;
  final String subtitle;

  const LandingItemWidget({
    super.key,
    required this.index,
    required this.title,
    required this.primaryTitle,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey;

    // Ilustrasi gambar_$index_light/dark.webp sudah memuat wordmark "CEMTrack"
    // + tagline-nya sendiri, jadi tidak perlu diulang lagi lewat Text di sini.
    final asset = 'assets/images/gambar_${index}_${isDark ? 'dark' : 'light'}.webp';

    final media = MediaQuery.of(context);
    final logicalWidth = media.size.width > 0 ? media.size.width : 400.0;
    final cacheWidth = (logicalWidth * media.devicePixelRatio)
        .round()
        .clamp(480, 1200);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Image.asset(
              asset,
              fit: BoxFit.fitWidth,
              cacheWidth: cacheWidth,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
                text: title,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: textColor),
                children: [
                  TextSpan(
                    text: ' $primaryTitle',
                    style:
                        styleTextPrimary(weight: FontWeight.bold, fontSize: 20),
                  )
                ]),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: greyColor),
          ),
        )
      ],
    );
  }
}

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
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'CEM',
              style: styleTextGreen(fontSize: 40, weight: FontWeight.bold),
            ),
            Text(
              'Track',
              style: styleTextPrimary(fontSize: 40, weight: FontWeight.bold),
            ),
          ],
        ),
        Text(
          'Carbon Emission Tracking',
          style: styleTextBlack(),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 8),
            child: Image.asset(
              'assets/images/landing_$index.webp',
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
                text: title,
                style: styleTextBlack(weight: FontWeight.bold, fontSize: 20),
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
            style: styleTextBlack(),
          ),
        )
      ],
    );
  }
}

import 'package:smart_emission_tracker/imports.dart';

class ConfirmationDialogWidget extends StatelessWidget {
  final String content;
  final Function() onConfirm;

  const ConfirmationDialogWidget({
    super.key,
    required this.content,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorDanger.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline,
                color: colorDanger,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Perhatian!',
              style: styleTextBlack(weight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: styleTextBlack(),
            ),
            const SizedBox(height: 32),
            WidgetElevatedButton(
              label: 'Ya',
              labelStyle: styleTextWhite(),
              onPressed: () {
                onConfirm();
              },
            ),
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text('Batal'),
            )
          ],
        ),
      ),
    );
  }
}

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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16),
      ),
      child: ConstrainedBox(
        // Tanpa batas ini, WidgetElevatedButton di bawah (default
        // width: double.infinity) melebar mengikuti constraint LONGGAR
        // bawaan Dialog (insetPadding default cuma 40px tiap sisi), jadi
        // popup konfirmasi ini bisa selebar hampir seluruh layar desktop -
        // dibatasi ke lebar modal yang wajar di sini.
        constraints: const BoxConstraints(maxWidth: 420),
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
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor),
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
      ),
    );
  }
}

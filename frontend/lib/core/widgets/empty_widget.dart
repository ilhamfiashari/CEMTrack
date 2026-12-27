import '../../imports.dart';

class WidgetEmpty extends StatelessWidget {
  final String message;

  const WidgetEmpty({super.key, this.message = 'Tidak ada data ditemukan!'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 48, top: 64, right: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const CemTrackEmblem(size: 96),
          const SizedBox(
            height: 16,
            width: double.infinity,
          ),
          Text(
            message,
            style: styleTextBlack(fontSize: 16, weight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

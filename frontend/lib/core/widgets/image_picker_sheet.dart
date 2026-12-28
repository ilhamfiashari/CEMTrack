import '../../imports.dart';

class ImagePickerSheet extends StatelessWidget {
  final Function(ImageSource) onChooseImage;

  const ImagePickerSheet({
    super.key,
    required this.onChooseImage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                onChooseImage(ImageSource.gallery);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(AppIcons.cameraFill, size: 40),
                  Text(
                    'Ambil dari kamera',
                    style: styleTextBlack(),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                onChooseImage(ImageSource.gallery);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(AppIcons.image, size: 40),
                  Text(
                    'Ambil dari galeri',
                    style: styleTextBlack(),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

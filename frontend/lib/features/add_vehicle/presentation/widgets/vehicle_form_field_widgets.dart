import 'package:dotted_border/dotted_border.dart';

import '../../../../imports.dart';

/// Blok bangunan tampilan form kendaraan (ikon+judul+subjudul, dropzone
/// foto, dan opsi segmented) yang dipakai bersama oleh [AddVehicleDialog]
/// (Tambah/Ubah Kendaraan sisi user) dan dialog serupa sisi admin - supaya
/// perbaikan visual di satu tempat otomatis konsisten di kedua sisi tanpa
/// menyalin ~150 baris kode yang sama dua kali.
class VehicleFieldLabel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const VehicleFieldLabel(
      {super.key, required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: kPrimaryColor),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            if (subtitle != null)
              Text(subtitle!,
                  style:
                      TextStyle(color: textColor.withAlpha(140), fontSize: 13)),
          ],
        ),
      ),
    ]);
  }
}

class VehiclePhotoPicker extends StatelessWidget {
  final XFile? selectedImage;
  final String? existingUrl;
  final VoidCallback onPick;
  final VoidCallback onClear;
  const VehiclePhotoPicker({
    super.key,
    required this.selectedImage,
    required this.existingUrl,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasPreview = selectedImage != null || existingUrl != null;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);

    // Sebelumnya kotak dropzone besar TETAP ditampilkan penuh lebar bahkan
    // saat foto sudah dipilih, dengan thumbnail kecil ditempel terpisah di
    // sampingnya - jaraknya jadi lebar & terlihat "kedua elemen tidak
    // berhubungan". Begitu ada foto, dropzone besar diganti satu kartu
    // ringkas (foto menempel langsung ke label/aksi di sebelahnya, tanpa
    // ruang kosong berlebih) - dropzone besar cuma tampil saat memang belum
    // ada foto.
    if (hasPreview) {
      return InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: ThemeCubit.isDarkActive
                    ? Colors.white12
                    : Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: selectedImage != null
                          ? (kIsWeb
                              ? Image.network(selectedImage!.path,
                                  fit: BoxFit.cover)
                              : Image.file(File(selectedImage!.path),
                                  fit: BoxFit.cover))
                          : WidgetNetworkImage(
                              imageUrl: existingUrl, width: 64, height: 64),
                    ),
                  ),
                  if (selectedImage != null)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: InkWell(
                        onTap: onClear,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                              color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.vehiclePhotoSelectedTitle,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(l10n.vehiclePhotoTapToChange,
                        style: TextStyle(color: _mutedText(), fontSize: 13.5)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _mutedText()),
            ],
          ),
        ),
      );
    }

    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: const Radius.circular(12),
        color: kPrimaryColor.withAlpha(90),
        dashPattern: const [8, 4],
      ),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: kPrimaryColor.withAlpha(20)),
              child:
                  const Icon(Icons.camera_alt_outlined, color: kPrimaryColor),
            ),
            const SizedBox(height: 8),
            Text(l10n.vehiclePhotoClickToUpload,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(l10n.vehiclePhotoDragDropHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: _mutedText(), fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Color _mutedText() =>
      ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
}

class VehicleSegmentOption extends StatelessWidget {
  final IconData icon;
  final double? iconSize;
  final Color? iconColor;
  final String label;
  final String? sublabel;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  const VehicleSegmentOption({
    super.key,
    required this.icon,
    this.iconSize,
    this.iconColor,
    required this.label,
    this.sublabel,
    required this.selected,
    this.activeColor = kPrimaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withAlpha(18)
              : (isDark ? const Color(0xFF1B1D33) : Colors.white),
          border: Border.all(
              color: selected
                  ? activeColor
                  : (isDark ? Colors.white24 : const Color(0xFFE4EAF3))),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon,
              size: iconSize ?? 18,
              color: selected ? activeColor : _muted(isDark)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                if (sublabel != null)
                  Text(sublabel!,
                      style: TextStyle(color: _muted(isDark), fontSize: 12)),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Color _muted(bool isDark) =>
      isDark ? Colors.white60 : const Color(0xFF71809D);
}

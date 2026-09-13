import '../../../../imports.dart';

/// Popup ringkasan kebijakan privasi CEMTrack, dibuka dari menu Pengaturan
/// > Bantuan & Informasi > Kebijakan Privasi. Statis (tidak ditarik dari
/// server) karena isinya memang tetap untuk aplikasi ini.
class PrivacyPolicyDialog extends StatelessWidget {
  const PrivacyPolicyDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(128),
      builder: (_) => const PrivacyPolicyDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF4B5563);

    final sections = <(String, String)>[
      (
        'Data yang Dikumpulkan',
        'Lokasi GPS selama perjalanan berlangsung, data kendaraan yang '
            'Anda daftarkan, serta hasil perhitungan emisi (CO2, CH4, N2O) '
            'dari setiap perjalanan.',
      ),
      (
        'Penggunaan Data',
        'Data dipakai untuk menghitung dan menampilkan rekap emisi, '
            'riwayat perjalanan, serta insight edukasi di dalam aplikasi. '
            'Data tidak dijual atau dibagikan untuk kepentingan iklan.',
      ),
      (
        'Pihak Ketiga',
        'Titik rute dikirim ke layanan peta (Geoapify/Nominatim/Google '
            'Maps) semata untuk menampilkan preview rute dan reverse '
            'geocoding nama lokasi.',
      ),
      (
        'Kontrol Anda',
        'Anda bisa mengekspor riwayat perjalanan sendiri lewat menu '
            'Pengaturan, dan menghubungi admin lewat Bantuan & FAQ untuk '
            'permintaan penghapusan akun.',
      ),
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kebijakan Privasi',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textColor),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: textColor),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (title, body) in sections) ...[
                        Text(
                          title,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: textColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: TextStyle(
                              fontSize: 14.5, color: greyColor, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

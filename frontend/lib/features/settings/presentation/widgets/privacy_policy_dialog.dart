import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/get_privacy_policy_usecase.dart';

import '../../../../imports.dart';

/// Popup kebijakan privasi CEMTrack, dibuka dari menu Pengaturan > Bantuan &
/// Informasi > Kebijakan Privasi. Isinya ditarik dari server (bisa diedit
/// admin lewat menu Kelola Kebijakan Privasi) - sebelumnya statis, di-hardcode
/// langsung di sini, sama untuk semua orang dan tidak bisa diubah tanpa
/// update aplikasi.
class PrivacyPolicyDialog extends StatefulWidget {
  const PrivacyPolicyDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(128),
      builder: (_) => const PrivacyPolicyDialog(),
    );
  }

  @override
  State<PrivacyPolicyDialog> createState() => _PrivacyPolicyDialogState();
}

class _PrivacyPolicyDialogState extends State<PrivacyPolicyDialog> {
  // Fallback kalau kebijakan dari backend gagal/belum sempat dimuat, supaya
  // popup ini tidak pernah tampil kosong - sama persis dengan isi statis
  // yang dulu di-hardcode di sini.
  String _content = 'Data yang Dikumpulkan\n'
      'Lokasi GPS selama perjalanan berlangsung, data kendaraan yang Anda '
      'daftarkan, serta hasil perhitungan emisi (CO2, CH4, N2O) dari setiap '
      'perjalanan.\n\n'
      'Penggunaan Data\n'
      'Data dipakai untuk menghitung dan menampilkan rekap emisi, riwayat '
      'perjalanan, serta insight edukasi di dalam aplikasi. Data tidak '
      'dijual atau dibagikan untuk kepentingan iklan.\n\n'
      'Pihak Ketiga\n'
      'Titik rute dikirim ke layanan peta (Geoapify/Nominatim/Google Maps) '
      'semata untuk menampilkan preview rute dan reverse geocoding nama '
      'lokasi.\n\n'
      'Kontrol Anda\n'
      'Anda bisa mengekspor riwayat perjalanan sendiri lewat menu '
      'Pengaturan, dan menghubungi admin lewat Bantuan & FAQ untuk '
      'permintaan penghapusan akun.';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await sl<GetPrivacyPolicyUseCase>().call(NoParams());
    if (!mounted) return;
    setState(() => _isLoading = false);
    result.fold(
      (_) => null,
      (policy) {
        if (policy.content.trim().isEmpty) return;
        setState(() => _content = policy.content);
      },
    );
  }

  /// Blok dipisah baris kosong ganda - kalau baris pertama blok pendek
  /// (kemungkinan judul bagian, sesuai konvensi isi bawaan/seed), tampilkan
  /// bold terpisah dari sisanya. Kalau tidak, tampilkan blok apa adanya
  /// sebagai satu paragraf - format ini sengaja longgar (bukan skema
  /// terstruktur judul+isi wajib) karena field-nya di server cuma satu teks
  /// bebas, supaya admin tidak dibatasi harus selalu menulis per-bagian.
  List<(String?, String)> get _blocks {
    final rawBlocks = _content.split(RegExp(r'\n\s*\n'));
    return rawBlocks.where((b) => b.trim().isNotEmpty).map((block) {
      final lines = block.trim().split('\n');
      if (lines.length > 1 && lines.first.trim().length <= 60) {
        return (lines.first.trim(), lines.skip(1).join('\n').trim());
      }
      return (null, block.trim());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF4B5563);
    final sections = _blocks;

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
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (title, body) in sections) ...[
                              if (title != null) ...[
                                Text(
                                  title,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: textColor),
                                ),
                                const SizedBox(height: 4),
                              ],
                              Text(
                                body,
                                style: TextStyle(
                                    fontSize: 14.5,
                                    color: greyColor,
                                    height: 1.5),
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

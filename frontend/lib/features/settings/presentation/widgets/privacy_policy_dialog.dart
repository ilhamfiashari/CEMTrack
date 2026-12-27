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
    showDialog(context: context, builder: (_) => const PrivacyPolicyDialog());
  }

  @override
  State<PrivacyPolicyDialog> createState() => _PrivacyPolicyDialogState();
}

class _PrivacyPolicyDialogState extends State<PrivacyPolicyDialog> {
  // Fallback kalau kebijakan dari backend gagal/belum sempat dimuat, supaya
  // popup ini tidak pernah tampil kosong - sama persis dengan isi statis
  // yang dulu di-hardcode di sini.
  String _content =
      'Data yang Dikumpulkan\n'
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
    result.fold((_) => null, (policy) {
      if (policy.content.trim().isEmpty) return;
      setState(() => _content = policy.content);
    });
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
    final p = AppPalette.of(context);
    return AppDialog(
      title: AppLocalizations.of(context)!.settingsPrivacy,
      maxWidth: 560,
      child: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (title, body)) in _blocks.indexed) ...[
                  if (i > 0) const SizedBox(height: 18),
                  if (title != null) ...[
                    Text(title, style: appPanelTitleStyle(p)),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    body,
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

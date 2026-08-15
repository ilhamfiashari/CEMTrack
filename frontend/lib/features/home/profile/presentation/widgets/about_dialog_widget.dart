// ignore_for_file: deprecated_member_use

import '../../../../../imports.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class AboutDialogWidget extends StatefulWidget {
  const AboutDialogWidget({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) => BlocProvider<ProfileBloc>(
        create: (context) => sl(),
        child: const AboutDialogWidget(),
      ),
    );
  }

  @override
  State<AboutDialogWidget> createState() => _AboutDialogWidgetState();
}

class _AboutDialogWidgetState extends State<AboutDialogWidget> {
  @override
  void initState() {
    context.read<ProfileBloc>().add(const ProfileEvent.getAbout());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: 400), // Batas maksimal lebar dialog
        child: SingleChildScrollView(
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              return state.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header (Title & Close Button)
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              const Align(
                                alignment: Alignment.center,
                                child: Text(
                                  'Tentang Aplikasi',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E232C),
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () => Navigator.of(context).pop(),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFF1E232C),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          Image.asset(
                            'assets/images/in_app_logo.webp',
                            height: 120,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              // Fallback jika gambar belum ada
                              return Container(
                                height: 120,
                                width: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text(
                                    'Logo\nCEMTrack',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),

                          // Versi Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFFF4F2FF), // Ungu sangat pudar
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Versi ' '${state.aboutApp?.version}',
                              style: const TextStyle(
                                color: Color(0xFF4C35F5), // Warna ungu teks
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Deskripsi
                          Text(
                            '${state.aboutApp?.description}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF4B5563),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Daftar Fitur
                          _buildFeatureItem(
                            icon: Icons.bar_chart_rounded,
                            iconColor: const Color(0xFF22C55E), // Hijau
                            iconBgColor: const Color(0xFFDCFCE7),
                            title: 'Pantau Emisi Kendaraan',
                            description:
                                'Lihat rata-rata emisi harian, mingguan,\nbulanan, dan tahunan.',
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureItem(
                            icon: Icons.local_gas_station_rounded,
                            iconColor: const Color(0xFF3B82F6), // Biru
                            iconBgColor: const Color(0xFFDBEAFE),
                            title: 'Perbandingan Bahan Bakar',
                            description:
                                'Bandingkan emisi antara Bensin dan\nSolar (Diesel).',
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureItem(
                            icon: Icons.history_rounded,
                            iconColor: const Color(0xFF4C35F5), // Ungu
                            iconBgColor: const Color(0xFFF4F2FF),
                            title: 'Histori Perjalanan',
                            description:
                                'Cek riwayat emisi dari setiap perjalanan\nAnda.',
                          ),
                          const SizedBox(height: 12),
                          _buildFeatureItem(
                            icon: Icons.shield_rounded,
                            iconColor: const Color(0xFFF59E0B), // Oranye
                            iconBgColor: const Color(0xFFFEF3C7),
                            title: 'Data Akurat',
                            description:
                                'Perhitungan emisi berdasarkan faktor\nemisi resmi dan terpercaya.',
                          ),
                          const SizedBox(height: 24),

                          // Footer / Copyright
                          Text(
                            '© ${DateFormat('yyyyy').format(DateTime.now())} '
                            '${state.aboutApp?.appName}'
                            '. Semua hak dilindungi.',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    );
            },
          ),
        ),
      ),
    );
  }

  /// Widget penyusun untuk masing-masing baris fitur
  Widget _buildFeatureItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E232C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Penanda tipis di form login saat mode maintenance aktif, supaya admin tahu
/// kenapa pengguna biasa tertolak dan bahwa hanya admin yang bisa masuk.
/// Tidak menampilkan apa pun bila maintenance tidak aktif.
class MaintenanceLoginNotice extends StatelessWidget {
  const MaintenanceLoginNotice({super.key});

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<MaintenanceController>()) {
      return const SizedBox.shrink();
    }
    final controller = sl<MaintenanceController>();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isActive) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Container(
            key: const ValueKey('maintenance-login-notice'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE0833A).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFFE0833A).withValues(alpha: .5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.construction_rounded,
                    size: 20, color: Color(0xFFE0833A)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      AppLocalizations.of(context)!.maintenanceLoginNotice,
                      style: const TextStyle(fontSize: 13.5, height: 1.35)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import 'fuel_prediction_detail_widget.dart';
import 'report_static_card.dart';
import 'xai_prediction_detail_widget.dart';

/// Baris "Prediksi Berdasarkan Bahan Bakar" + "Faktor Paling Berpengaruh
/// (XAI)" - berdampingan 2 kolom di layar lebar, ditumpuk di layar sempit.
/// Sebelumnya ketiga kartu (termasuk "Prediksi Berdasarkan Gas", sekarang
/// dipindah ke sebelah grafik tren di [AdminReportWidget]) dibungkus
/// [ExpansionTile] tertutup satu per satu - diganti [ReportStaticCard] yang
/// SELALU terbuka, menyamai mockup.
class ReportExpansionListWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportExpansionListWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Tanpa padding sendiri - lihat catatan yang sama di
    // ReportHeaderWidget.
    return LayoutBuilder(
      builder: (context, constraints) {
        final fuelCard = ReportStaticCard(
          icon: Icons.assignment_outlined,
          iconColor: const Color(0xFF3B82F6),
          title: l10n.adminPredictionByFuelTitle,
          child: FuelPredictionDetailWidget(data: data),
        );
        final xaiCard = ReportStaticCard(
          icon: Icons.auto_awesome_outlined,
          iconColor: const Color(0xFF8B5CF6),
          title: l10n.adminXaiFactorsTitle,
          child: XaiPredictionDetailWidget(data: data),
        );

        if (constraints.maxWidth >= 900) {
          // TIDAK pakai IntrinsicHeight - fuelCard/xaiCard sama-sama
          // ber-root LayoutBuilder ([ReportStaticCard]), dan
          // IntrinsicHeight tidak didukung untuk subtree yang mengandung
          // LayoutBuilder (melempar exception "LayoutBuilder does not
          // support returning intrinsic dimensions" saat dijalankan,
          // bikin seluruh halaman blank). Tinggi kedua kartu jadi tidak
          // dijamin sama persis, tapi itu jauh lebih baik daripada
          // halaman gagal render sama sekali.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: fuelCard),
              const SizedBox(width: 16),
              Expanded(child: xaiCard),
            ],
          );
        }

        return Column(
          children: [
            fuelCard,
            const SizedBox(height: 16),
            xaiCard,
          ],
        );
      },
    );
  }
}

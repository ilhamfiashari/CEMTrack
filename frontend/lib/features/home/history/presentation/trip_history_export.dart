import '../../../settings/data/trip_pdf_exporter.dart';
import '../../../../imports.dart';

/// Ekspor riwayat perjalanan dari layar Riwayat: mengunduh PDF berisi
/// perjalanan yang cocok dengan filter yang sedang aktif (kendaraan, periode,
/// pencarian), diurutkan sesuai pilihan pengguna (terbaru dulu secara bawaan).
class TripHistoryExport {
  /// Ringkasan filter untuk kepala PDF (kosong bila tidak ada filter).
  static String summarize({
    String? vehicleLabel,
    DateTimeRange? dateRange,
    String query = '',
    required bool newestFirst,
  }) {
    final parts = <String>[
      if (vehicleLabel != null) 'Kendaraan $vehicleLabel',
      if (dateRange != null)
        'Periode ${DateFormat('d MMM yyyy').format(dateRange.start)} - '
            '${DateFormat('d MMM yyyy').format(dateRange.end)}',
      if (query.trim().isNotEmpty) 'Pencarian "${query.trim()}"',
      newestFirst ? 'Terbaru dulu' : 'Terlama dulu',
    ];
    return parts.join(' | ');
  }

  /// Menjalankan ekspor dan menampilkan hasilnya lewat snackbar. Mengembalikan
  /// `true` bila file berhasil dibuat/diunduh.
  static Future<bool> run(
    BuildContext context, {
    required bool newestFirst,
    int? vehicleId,
    String? vehicleLabel,
    DateTimeRange? dateRange,
    String query = '',
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('yyyy-MM-dd');
    var exported = false;
    try {
      exported = await TripPdfExporter.export(
        sort: newestFirst ? 'desc' : 'asc',
        vehicleId: vehicleId?.toString(),
        startDate:
            dateRange != null ? dateFormat.format(dateRange.start) : null,
        endDate: dateRange != null ? dateFormat.format(dateRange.end) : null,
        query: query.trim().isEmpty ? null : query.trim(),
        filterSummary: summarize(
          vehicleLabel: vehicleLabel,
          dateRange: dateRange,
          query: query,
          newestFirst: newestFirst,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Ekspor riwayat perjalanan gagal: $error\n$stackTrace');
    }
    if (context.mounted) {
      CommonUtils.showSnackbar(
        context: context,
        content:
            exported ? l10n.historyExportSuccess : l10n.historyExportFailed,
        bgColor: exported ? colorSuccess : colorDanger,
      );
    }
    return exported;
  }
}

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../imports.dart';
import '../../home/history/domain/entities/trip_history_entity.dart';
import '../../home/history/domain/usecases/get_trip_list_usecase.dart';

/// Ekspor seluruh riwayat perjalanan pengguna ke PDF, dipicu dari menu
/// Pengaturan > Riwayat & Data > Ekspor Data Perjalanan.
///
/// Backend membatasi `per_page` maksimal 50 (lihat
/// ChemTrackingController::tripList), jadi seluruh riwayat diambil dengan
/// menarik halaman demi halaman sampai habis (dibatasi 20 halaman/1000 trip
/// supaya tidak menarik data tanpa batas kalau riwayat pengguna sangat
/// panjang).
class TripPdfExporter {
  /// Tanpa argumen: seluruh riwayat, terbaru dulu (menu Pengaturan). Dari layar
  /// Riwayat Perjalanan, teruskan filter yang sedang aktif supaya PDF-nya sama
  /// dengan daftar yang dilihat pengguna; [filterSummary] dicetak di kepala PDF.
  static Future<bool> export({
    String sort = 'desc',
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
    String? filterSummary,
  }) async {
    final page = await _fetchAllTrips(
      sort: sort,
      vehicleId: vehicleId,
      startDate: startDate,
      endDate: endDate,
      query: query,
    );
    if (page == null) return false;

    final document = _buildDocument(page, filterSummary);
    // sharePdf mengunduh file di web (anchor `download`) dan membuka lembar
    // bagikan di aplikasi native. layoutPdf hanya membuka dialog cetak yang
    // di browser HP mudah diblokir sehingga tombol terlihat tidak bereaksi.
    return Printing.sharePdf(
      bytes: await document.save(),
      filename: 'riwayat-perjalanan-cemtrack.pdf',
    );
  }

  static Future<TripHistoryPageEntity?> _fetchAllTrips({
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  }) async {
    final items = <TripHistoryItemEntity>[];
    var totals = const TripHistoryTotalsEntity();
    var page = 1;
    var lastPage = 1;

    do {
      final result = await sl<GetTripListUseCase>().call(
        GetTripListParams(
          page: page,
          perPage: 50,
          sort: sort,
          vehicleId: vehicleId,
          startDate: startDate,
          endDate: endDate,
          query: query,
        ),
      );

      TripHistoryPageEntity? fetched;
      result.fold((_) {}, (p) => fetched = p);
      if (fetched == null) return null;

      items.addAll(fetched!.items);
      totals = fetched!.totals;
      lastPage = fetched!.lastPage;
      page++;
    } while (page <= lastPage && page <= 20);

    return TripHistoryPageEntity(
      items: items,
      currentPage: 1,
      perPage: items.length,
      total: totals.trips,
      lastPage: 1,
      totals: totals,
    );
  }

  static pw.Document _buildDocument(
      TripHistoryPageEntity page, String? filterSummary) {
    final document = pw.Document();
    final generatedAt = DateFormat('d MMMM yyyy, HH:mm').format(DateTime.now());
    final dateFormat = DateFormat('d MMM yyyy HH:mm');

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'CEMTrack - Laporan Riwayat Perjalanan',
              style: const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text('Dibuat pada $generatedAt',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            if (filterSummary != null && filterSummary.isNotEmpty)
              pw.Text('Filter: $filterSummary',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey700)),
            pw.SizedBox(height: 12),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Halaman ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          _buildSummary(page.totals),
          pw.SizedBox(height: 16),
          if (page.items.isEmpty)
            pw.Text('Belum ada data perjalanan yang tercatat.')
          else
            pw.TableHelper.fromTextArray(
              headerStyle: const pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                  color: PdfColors.white),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.blue800),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignment: pw.Alignment.centerLeft,
              headers: const [
                'Tanggal',
                'Kendaraan',
                'Asal',
                'Tujuan',
                'Jarak (km)',
                'Durasi (menit)',
                'CO2 (g)',
                'CH4 (g)',
                'N2O (g)',
              ],
              data: page.items
                  .map((trip) => [
                        trip.startTime != null
                            ? dateFormat.format(trip.startTime!.toLocal())
                            : '-',
                        trip.vehicleName ?? '-',
                        trip.startLocationName ?? '-',
                        trip.endLocationName ?? '-',
                        trip.distanceKm.toStringAsFixed(1),
                        trip.durationMinutes.toString(),
                        trip.co2Gram.toStringAsFixed(1),
                        trip.ch4Gram.toStringAsFixed(1),
                        trip.n2oGram.toStringAsFixed(1),
                      ])
                  .toList(),
            ),
        ],
      ),
    );

    return document;
  }

  static pw.Widget _statTile(String label, String value) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.Text(value,
              style:
                  const pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        ],
      );

  static pw.Widget _buildSummary(TripHistoryTotalsEntity totals) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _statTile('Total Perjalanan', '${totals.trips}'),
        _statTile('Total Jarak', '${totals.distanceKm.toStringAsFixed(1)} km'),
        _statTile('Total Durasi', '${totals.durationMinutes} menit'),
        _statTile('Total Emisi',
            '${(totals.emissionGram / 1000).toStringAsFixed(2)} kg CO2e'),
      ],
    );
  }
}

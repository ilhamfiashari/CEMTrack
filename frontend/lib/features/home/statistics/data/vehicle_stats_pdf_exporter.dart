import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../imports.dart';
import '../domain/entities/vehicle_emission_summary_entity.dart';

/// Ekspor "Ringkasan Statistik Perjalanan" (tabel per-kendaraan di menu
/// Statistik) ke PDF - persis data yang sedang ditampilkan di layar (sudah
/// mengikuti filter periode/tanggal/kendaraan di atasnya, dan kotak
/// pencarian tabel ini sendiri kalau sedang dipakai), bukan menarik ulang
/// data terpisah.
class VehicleStatsPdfExporter {
  /// Mengunduh PDF di web dan membuka lembar bagikan di aplikasi native.
  ///
  /// [Printing.layoutPdf] hanya membuka dialog cetak. Di browser dialog itu
  /// dapat diblokir atau tersembunyi sehingga tombol Export terlihat seperti
  /// tidak melakukan apa-apa. [Printing.sharePdf] menggunakan anchor dengan
  /// atribut `download` pada web, jadi file PDF langsung diunduh.
  static Future<bool> export({
    required List<VehicleEmissionItemEntity> vehicles,
    required String periodLabel,
  }) async {
    final document = _buildDocument(vehicles, periodLabel);
    return Printing.sharePdf(
      bytes: await document.save(),
      filename: 'ringkasan-statistik-cemtrack.pdf',
    );
  }

  static pw.Document _buildDocument(
      List<VehicleEmissionItemEntity> vehicles, String periodLabel) {
    final document = pw.Document();
    final generatedAt = DateFormat('d MMMM yyyy, HH:mm').format(DateTime.now());

    final totalTrips = vehicles.fold<int>(0, (s, v) => s + v.trips);
    final totalDistance = vehicles.fold<double>(0, (s, v) => s + v.distanceKm);
    final totalCo2 = vehicles.fold<double>(0, (s, v) => s + v.co2Gram);
    final totalCh4 = vehicles.fold<double>(0, (s, v) => s + v.ch4Gram);
    final totalN2o = vehicles.fold<double>(0, (s, v) => s + v.n2oGram);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'CEMTrack - Ringkasan Statistik Perjalanan',
              style: const pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text('Periode: $periodLabel',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            pw.Text('Dibuat pada $generatedAt',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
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
          if (vehicles.isEmpty)
            pw.Text('Belum ada data untuk periode/kendaraan yang dipilih.')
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
                'No',
                'Kendaraan',
                'Total Perjalanan',
                'Total Jarak (km)',
                'Kecepatan Rata-rata (km/jam)',
                'CO2 (g)',
                'CH4 (g)',
                'N2O (g)',
              ],
              data: [
                for (var i = 0; i < vehicles.length; i++)
                  [
                    '${i + 1}',
                    vehicles[i].vehicleName,
                    '${vehicles[i].trips}',
                    vehicles[i].distanceKm.toStringAsFixed(1),
                    vehicles[i].avgSpeedKmh.toStringAsFixed(1),
                    vehicles[i].co2Gram.toStringAsFixed(1),
                    vehicles[i].ch4Gram.toStringAsFixed(1),
                    vehicles[i].n2oGram.toStringAsFixed(1),
                  ],
                [
                  '',
                  'Total',
                  '$totalTrips',
                  totalDistance.toStringAsFixed(1),
                  '-',
                  totalCo2.toStringAsFixed(1),
                  totalCh4.toStringAsFixed(1),
                  totalN2o.toStringAsFixed(1),
                ],
              ],
            ),
        ],
      ),
    );

    return document;
  }
}

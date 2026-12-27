import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:smart_emission_tracker/core/utils/pdf_brand.dart';
import 'package:printing/printing.dart';

import '../../../../imports.dart';
import '../data/models/admin_bug_report_models.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_labels.dart';

/// Tombol "Ekspor Rekap" di halaman admin Rekap Laporan Bug & Fitur - sama
/// polanya dengan TripPdfExporter (tarik semua halaman yang cocok dengan
/// filter aktif lewat endpoint JSON yang sudah terautentikasi, lalu render
/// PDF di klien). Endpoint CSV di backend (AdminBugReportController::
/// export()) sengaja TIDAK dipanggil langsung dari sini - DioClient selalu
/// memaksa responseType JSON, jadi body CSV-nya akan gagal diparse.
class AdminBugReportPdfExporter {
  static Future<bool> export({
    required AppLocalizations l10n,
    String? typeFilter,
    String? status,
    String? priority,
    int? days,
    String? query,
  }) async {
    final items = await _fetchAll(
      typeFilter: typeFilter,
      status: status,
      priority: priority,
      days: days,
      query: query,
    );
    if (items == null) return false;

    final document = _buildDocument(l10n, items);
    return Printing.sharePdf(
      bytes: await document.save(),
      filename: 'rekap-laporan-bug-fitur-cemtrack.pdf',
    );
  }

  static Future<List<AdminBugReportEntity>?> _fetchAll({
    String? typeFilter,
    String? status,
    String? priority,
    int? days,
    String? query,
  }) async {
    final items = <AdminBugReportEntity>[];
    var page = 1;
    var lastPage = 1;

    try {
      do {
        final response = await sl<DioClient>().get(
          endpoint: '/admin/bug-reports',
          queryParameters: {
            if (typeFilter != null) 'type': typeFilter,
            if (status != null) 'status': status,
            if (priority != null) 'priority': priority,
            if (days != null) 'days': days,
            if (query != null) 'q': query,
            'page': page,
            'per_page': 100,
          },
        );
        final parsed = AdminBugReportPageEntity.fromJson(
          Map<String, dynamic>.from(response as Map),
        );
        items.addAll(parsed.items);
        lastPage = parsed.lastPage;
        page++;
      } while (page <= lastPage && page <= 20);
    } catch (_) {
      return null;
    }

    return items;
  }

  static pw.Document _buildDocument(
    AppLocalizations l10n,
    List<AdminBugReportEntity> items,
  ) {
    final document = pw.Document();
    final generatedAt = DateFormat('d MMMM yyyy, HH:mm').format(DateTime.now());
    final dateFormat = DateFormat('d MMM yyyy HH:mm');

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pdfBrandTitle('Rekap Laporan Bug & Fitur'),
            pw.SizedBox(height: 2),
            pw.Text(
              'Dibuat pada $generatedAt',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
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
          if (items.isEmpty)
            pw.Text('Tidak ada laporan yang cocok dengan filter ini.')
          else
            pw.TableHelper.fromTextArray(
              headerStyle: const pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue800,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignment: pw.Alignment.centerLeft,
              headers: const [
                'Judul',
                'Jenis',
                'Kategori',
                'Status',
                'Prioritas',
                'Pelapor',
                'Tanggal',
              ],
              data: items
                  .map(
                    (r) => [
                      r.title,
                      r.type == 'bug' ? 'Bug' : 'Saran Fitur',
                      r.category,
                      statusLabel(l10n, r.status),
                      priorityLabel(l10n, r.priority),
                      r.reporter?.name ?? '-',
                      r.createdAt != null
                          ? dateFormat.format(r.createdAt!.toLocal())
                          : '-',
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );

    return document;
  }
}

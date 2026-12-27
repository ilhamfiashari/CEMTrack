import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../widgets/cemtrack_brand.dart';

/// Judul laporan PDF: tulisan CEMTrack yang sama dengan di aplikasi, lalu
/// nama laporannya.
pw.Widget pdfBrandTitle(String title) => pw.RichText(
  text: pw.TextSpan(
    style: pw.TextStyle(
      fontSize: 16,
      fontWeight: pw.FontWeight.bold,
      color: PdfColor.fromInt(CemTrackColors.inkDay.toARGB32()),
    ),
    children: [
      pw.TextSpan(
        text: 'CEM',
        style: pw.TextStyle(
          color: PdfColor.fromInt(CemTrackColors.greenDay.toARGB32()),
        ),
      ),
      pw.TextSpan(text: 'Track - $title'),
    ],
  ),
);

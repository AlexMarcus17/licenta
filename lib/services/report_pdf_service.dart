import 'dart:io';

import 'package:licenta_ubb/models/report_frame.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReportPdfService {
  static String formatTimestamp(int timeMs) {
    final duration = Duration(milliseconds: timeMs);
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(duration.inMinutes.remainder(60))}:'
        '${twoDigits(duration.inSeconds.remainder(60))}';
  }

  static Future<String?> createFromFrames(List<ReportFrame> frames) async {
    if (frames.isEmpty) return null;

    try {
      final pdf = pw.Document();
      var pageCount = 0;

      for (var i = 0; i < frames.length; i++) {
        final frame = frames[i];
        final frameFile = File(frame.imagePath);
        if (!await frameFile.exists()) continue;

        final imageBytes = await frameFile.readAsBytes();
        final image = pw.MemoryImage(imageBytes);
        final timestamp = formatTimestamp(frame.timeMs);
        pageCount++;

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(24),
            build: (context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Text(
                    'Frame ${i + 1}',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Timestamp: $timestamp',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Expanded(
                    child: pw.Center(
                      child: pw.Image(image, fit: pw.BoxFit.contain),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }

      if (pageCount == 0) return null;

      final dir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(await pdf.save(), flush: true);
      return outputPath;
    } catch (_) {
      return null;
    }
  }
}

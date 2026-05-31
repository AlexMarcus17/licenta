import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/services/report_pdf_service.dart';

void main() {
  group('ReportPdfService.formatTimestamp', () {
    test('formats zero', () {
      expect(ReportPdfService.formatTimestamp(0), '00:00');
    });

    test('formats minutes and seconds', () {
      expect(ReportPdfService.formatTimestamp(90000), '01:30');
    });

    test('uses remainder within hour', () {
      expect(ReportPdfService.formatTimestamp(125000), '02:05');
    });
  });
}

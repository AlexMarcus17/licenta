import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/services/export_overlay.dart';

void main() {
  group('ExportTextOverlay.resolveEndTimeMilliseconds', () {
    test('uses video duration when end is sentinel', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 0,
      );
      expect(overlay.resolveEndTimeMilliseconds(10000), 10000);
    });

    test('uses explicit end when set', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 0,
        endTimeMilliseconds: 5000,
      );
      expect(overlay.resolveEndTimeMilliseconds(10000), 5000);
    });
  });

  group('ExportTextOverlay.spansEntireVideo', () {
    test('true for default sentinel end at start zero', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 0,
      );
      expect(overlay.spansEntireVideo(60000), isTrue);
    });

    test('false when start is not zero', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 1000,
      );
      expect(overlay.spansEntireVideo(60000), isFalse);
    });

    test('true when explicit end covers full duration', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 0,
        endTimeMilliseconds: 60000,
      );
      expect(overlay.spansEntireVideo(60000), isTrue);
    });

    test('false for partial explicit range', () {
      const overlay = ExportTextOverlay(
        pngPath: '/a.png',
        startTimeMilliseconds: 0,
        endTimeMilliseconds: 30000,
      );
      expect(overlay.spansEntireVideo(60000), isFalse);
    });
  });
}

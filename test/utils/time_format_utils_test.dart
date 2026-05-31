import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/utils/time_format_utils.dart';

void main() {
  group('TimeFormatUtils.formatMilliseconds', () {
    test('formats zero', () {
      expect(TimeFormatUtils.formatMilliseconds(0), '00:00');
    });

    test('formats seconds only', () {
      expect(TimeFormatUtils.formatMilliseconds(5000), '00:05');
    });

    test('formats minutes and seconds', () {
      expect(TimeFormatUtils.formatMilliseconds(65000), '01:05');
    });

    test('floors partial seconds', () {
      expect(TimeFormatUtils.formatMilliseconds(1999), '00:01');
    });
  });

  group('TimeFormatUtils.parseToMilliseconds', () {
    test('parses valid mm:ss', () {
      expect(TimeFormatUtils.parseToMilliseconds('01:30'), 90000);
    });

    test('parses zero', () {
      expect(TimeFormatUtils.parseToMilliseconds('00:00'), 0);
    });

    test('trims whitespace', () {
      expect(TimeFormatUtils.parseToMilliseconds(' 01:00 '), 60000);
    });

    test('returns null for single part', () {
      expect(TimeFormatUtils.parseToMilliseconds('30'), isNull);
    });

    test('returns null for three parts', () {
      expect(TimeFormatUtils.parseToMilliseconds('0:0:0'), isNull);
    });

    test('returns null for non-numeric parts', () {
      expect(TimeFormatUtils.parseToMilliseconds('ab:cd'), isNull);
    });

    test('returns null when seconds >= 60', () {
      expect(TimeFormatUtils.parseToMilliseconds('00:60'), isNull);
    });

    test('returns null for negative minutes', () {
      expect(TimeFormatUtils.parseToMilliseconds('-1:00'), isNull);
    });
  });

  group('TimeFormatUtils.isValidTiming', () {
    const videoDuration = 120000;

    test('accepts valid range within video', () {
      expect(
        TimeFormatUtils.isValidTiming(
          startText: '00:10',
          endText: '01:00',
          videoDurationMilliseconds: videoDuration,
        ),
        isTrue,
      );
    });

    test('rejects start after end', () {
      expect(
        TimeFormatUtils.isValidTiming(
          startText: '01:00',
          endText: '00:10',
          videoDurationMilliseconds: videoDuration,
        ),
        isFalse,
      );
    });

    test('rejects end beyond video duration', () {
      expect(
        TimeFormatUtils.isValidTiming(
          startText: '00:00',
          endText: '02:01',
          videoDurationMilliseconds: videoDuration,
        ),
        isFalse,
      );
    });

    test('rejects invalid format', () {
      expect(
        TimeFormatUtils.isValidTiming(
          startText: 'bad',
          endText: '01:00',
          videoDurationMilliseconds: videoDuration,
        ),
        isFalse,
      );
    });
  });

  group('TimeFormatUtils.parseValidTiming', () {
    test('returns parsed values when valid', () {
      final result = TimeFormatUtils.parseValidTiming(
        startText: '00:05',
        endText: '00:15',
        videoDurationMilliseconds: 60000,
      );
      expect(result, isNotNull);
      expect(result!.startMs, 5000);
      expect(result.endMs, 15000);
    });

    test('returns null when invalid', () {
      expect(
        TimeFormatUtils.parseValidTiming(
          startText: '00:20',
          endText: '00:10',
          videoDurationMilliseconds: 60000,
        ),
        isNull,
      );
    });
  });
}

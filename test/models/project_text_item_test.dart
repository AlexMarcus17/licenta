import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/models/position.dart';
import 'package:licenta_ubb/models/project_text_item.dart';

ProjectTextItem _textItem({
  int start = 0,
  int end = kTextEndTimeUseVideoDuration,
}) {
  return ProjectTextItem(
    id: 't1',
    text: 'Hello',
    position: const Position(x: 0, y: 0),
    colorValue: 0xFFFFFFFF,
    fontSize: 24,
    fontWeight: 6,
    fontFamily: 'Default',
    textAlign: 2,
    startTimeMilliseconds: start,
    endTimeMilliseconds: end,
  );
}

void main() {
  group('ProjectTextItem.resolveEndTimeMilliseconds', () {
    test('returns video duration for sentinel end', () {
      expect(_textItem().resolveEndTimeMilliseconds(5000), 5000);
    });

    test('returns explicit end', () {
      expect(
        _textItem(end: 3000).resolveEndTimeMilliseconds(5000),
        3000,
      );
    });
  });

  group('ProjectTextItem.isVisibleAt', () {
    test('visible at start and end inclusive', () {
      final item = _textItem(start: 1000, end: 3000);
      expect(item.isVisibleAt(1000, 5000), isTrue);
      expect(item.isVisibleAt(3000, 5000), isTrue);
    });

    test('not visible before start', () {
      final item = _textItem(start: 1000, end: 3000);
      expect(item.isVisibleAt(999, 5000), isFalse);
    });

    test('not visible after end', () {
      final item = _textItem(start: 1000, end: 3000);
      expect(item.isVisibleAt(3001, 5000), isFalse);
    });

    test('full video with sentinel end', () {
      final item = _textItem();
      expect(item.isVisibleAt(0, 10000), isTrue);
      expect(item.isVisibleAt(10000, 10000), isTrue);
      expect(item.isVisibleAt(10001, 10000), isFalse);
    });
  });
}

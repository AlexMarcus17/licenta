import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/models/position.dart';

void main() {
  group('Position', () {
    test('fromOffset and toOffset round-trip', () {
      const offset = Offset(12.5, 34.0);
      final position = Position.fromOffset(offset);
      expect(position.x, 12.5);
      expect(position.y, 34.0);
      expect(position.toOffset(), offset);
    });

    test('toJson and fromJson round-trip', () {
      const position = Position(x: 1.0, y: 2.0);
      final json = position.toJson();
      expect(Position.fromJson(json), position);
    });

    test('fromJson defaults missing values to zero', () {
      expect(Position.fromJson({}), const Position(x: 0, y: 0));
    });

    test('copyWith overrides fields', () {
      const position = Position(x: 1, y: 2);
      expect(position.copyWith(x: 10), const Position(x: 10, y: 2));
    });

    test('equality', () {
      expect(const Position(x: 1, y: 2), const Position(x: 1, y: 2));
      expect(const Position(x: 1, y: 2), isNot(const Position(x: 0, y: 2)));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/models/project_sound.dart';

void main() {
  group('ProjectSound', () {
    const sound = ProjectSound(
      filePath: '/audio.mp3',
      startTimeMilliseconds: 1500,
    );

    test('startTime duration', () {
      expect(sound.startTime, const Duration(milliseconds: 1500));
    });

    test('toJson and fromJson round-trip', () {
      final json = sound.toJson();
      expect(json['filePath'], '/audio.mp3');
      expect(json['startTime'], 1500);

      final restored = ProjectSound.fromJson(json);
      expect(restored, sound);
    });

    test('copyWith', () {
      expect(
        sound.copyWith(startTimeMilliseconds: 2000).startTimeMilliseconds,
        2000,
      );
    });

    test('fromJson defaults', () {
      final restored = ProjectSound.fromJson({});
      expect(restored.filePath, '');
      expect(restored.startTimeMilliseconds, 0);
    });
  });
}

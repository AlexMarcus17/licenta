import 'package:flutter_test/flutter_test.dart';
import 'package:licenta_ubb/utils.dart';

void main() {
  group('PathUtils.sanitizePath', () {
    test('strips file:// prefix', () {
      expect(
        PathUtils.sanitizePath('file:///path/to/video.mp4'),
        '/path/to/video.mp4',
      );
    });

    test('leaves normal paths unchanged', () {
      const path = '/var/mobile/video.mp4';
      expect(PathUtils.sanitizePath(path), path);
    });
  });
}

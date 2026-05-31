import 'dart:io';

class PathUtils {

  static String sanitizePath(String path) {
    if (path.startsWith('file://')) {
      return path.replaceFirst('file://', '');
    }
    return path;
  }

  static Future<void> ensureOutputDirectory(String outputPath) async {
    if (Platform.isAndroid) {
      final outputFile = File(outputPath);
      final outputDir = outputFile.parent;
      if (!await outputDir.exists()) {
        await outputDir.create(recursive: true);
      }
    }
  }
}

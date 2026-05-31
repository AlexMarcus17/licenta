class TimeFormatUtils {
  TimeFormatUtils._();

  static String formatMilliseconds(int milliseconds) {
    final totalSeconds = (milliseconds / 1000).floor();
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static int? parseToMilliseconds(String input) {
    final trimmed = input.trim();
    final parts = trimmed.split(':');
    if (parts.length != 2) return null;

    final minutes = int.tryParse(parts[0]);
    final seconds = int.tryParse(parts[1]);
    if (minutes == null || seconds == null) return null;
    if (minutes < 0 || seconds < 0 || seconds >= 60) return null;

    return (minutes * 60 + seconds) * 1000;
  }

  static bool isValidTiming({
    required String startText,
    required String endText,
    required int videoDurationMilliseconds,
  }) {
    final startMs = parseToMilliseconds(startText);
    final endMs = parseToMilliseconds(endText);
    if (startMs == null || endMs == null) return false;
    if (startMs < 0 || endMs > videoDurationMilliseconds) return false;
    if (startMs > endMs) return false;
    return true;
  }

  static ({int startMs, int endMs})? parseValidTiming({
    required String startText,
    required String endText,
    required int videoDurationMilliseconds,
  }) {
    if (!isValidTiming(
      startText: startText,
      endText: endText,
      videoDurationMilliseconds: videoDurationMilliseconds,
    )) {
      return null;
    }
    return (
      startMs: parseToMilliseconds(startText)!,
      endMs: parseToMilliseconds(endText)!,
    );
  }
}

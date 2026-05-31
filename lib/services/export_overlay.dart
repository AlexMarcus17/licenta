import 'package:licenta_ubb/models/project_text_item.dart';

class ExportTextOverlay {
  final String pngPath;
  final int startTimeMilliseconds;
  final int endTimeMilliseconds;

  const ExportTextOverlay({
    required this.pngPath,
    required this.startTimeMilliseconds,
    this.endTimeMilliseconds = kTextEndTimeUseVideoDuration,
  });

  int resolveEndTimeMilliseconds(int videoDurationMilliseconds) {
    if (endTimeMilliseconds == kTextEndTimeUseVideoDuration) {
      return videoDurationMilliseconds;
    }
    return endTimeMilliseconds;
  }

  bool spansEntireVideo(int videoDurationMilliseconds) {
    if (startTimeMilliseconds != 0) return false;
    return endTimeMilliseconds == kTextEndTimeUseVideoDuration ||
        resolveEndTimeMilliseconds(videoDurationMilliseconds) >=
            videoDurationMilliseconds;
  }
}

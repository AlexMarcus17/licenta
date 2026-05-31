import 'dart:io';

import 'package:licenta_ubb/models/project.dart';
import 'package:licenta_ubb/services/export_overlay.dart';
import 'package:licenta_ubb/services/ffmpeg_video_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class VideoExportService {
  static Future<String> generateFinalVideo(
    Project project, {
    String? watermarkOverlayPath,
    List<ExportTextOverlay> textOverlays = const [],
    required int videoDurationMilliseconds,
    void Function(double)? onProgress,
  }) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(appDocDir.path, 'exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }

    final outputPath = p.join(
      exportsDir.path,
      'export_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final overlayPngPaths = <String>[
      if (watermarkOverlayPath != null) watermarkOverlayPath,
      ...textOverlays.map((t) => t.pngPath),
    ];

    onProgress?.call(0.1);
    final baseVideoPath =
        await FfmpegVideoService.createBaseVideoWithOriginalAspectRatio(
      project,
    );

    onProgress?.call(0.5);
    final overlayVideoPath = await FfmpegVideoService.applyExportOverlays(
      baseVideoPath,
      watermarkPngPath: watermarkOverlayPath,
      textOverlays: textOverlays,
      videoDurationMilliseconds: videoDurationMilliseconds,
      playbackSpeed: project.playbackSpeed,
    );

    onProgress?.call(0.9);
    await FfmpegVideoService.addSoundToVideo(
      overlayVideoPath,
      project,
      outputPath,
    );

    final tempVideos = <String>{baseVideoPath};
    if (overlayVideoPath != baseVideoPath) {
      tempVideos.add(overlayVideoPath);
    }
    await FfmpegVideoService.cleanupTempFiles(tempVideos.toList());
    await FfmpegVideoService.cleanupTempFiles(overlayPngPaths);

    onProgress?.call(1.0);
    return outputPath;
  }
}

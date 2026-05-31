// ignore_for_file: empty_catches

import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:licenta_ubb/models/project.dart';
import 'package:licenta_ubb/services/export_overlay.dart';
import 'package:licenta_ubb/utils.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FfmpegVideoService {
  static Future<String> removeAudioFromVideo(String inputPath) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final outputPath = p.join(
      appDocDir.path,
      'no_audio_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    if (Platform.isIOS) {
      final ffmpegCommand = '-i "$inputPath" -c copy -an "$outputPath"';
      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && returnCode.isValueSuccess()) {
        return outputPath;
      } else {
        final logs = await session.getAllLogsAsString();
        throw Exception('FFmpeg remove audio failed: $logs');
      }
    } else {
      final sanitizedInput = PathUtils.sanitizePath(inputPath);
      final sanitizedOutput = PathUtils.sanitizePath(outputPath);

      final inputFile = File(sanitizedInput);
      if (!await inputFile.exists()) {
        throw Exception('Input file does not exist: $sanitizedInput');
      }

      await PathUtils.ensureOutputDirectory(outputPath);

      final args = [
        '-y',
        '-i',
        sanitizedInput,
        '-c',
        'copy',
        '-an',
        sanitizedOutput,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && returnCode.isValueSuccess()) {
        return outputPath;
      } else {
        final logs = await session.getAllLogsAsString();
        throw Exception('FFmpeg remove audio failed: $logs');
      }
    }
  }

  static Future<String> createBaseVideoWithOriginalAspectRatio(
    Project project,
  ) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final tempPath = p.join(
      appDocDir.path,
      'temp_base_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final inputVideoPath = project.videoPath;

    if (project.playbackSpeed == 1.0) {
      if (Platform.isIOS) {
        final ffmpegCommand = '-i "$inputVideoPath" -c copy "$tempPath"';
        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
          return tempPath;
        }
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to create base video: $logs');
      }

      final sanitizedInput = PathUtils.sanitizePath(inputVideoPath);
      final sanitizedOutput = PathUtils.sanitizePath(tempPath);
      final inputFile = File(sanitizedInput);
      if (!await inputFile.exists()) {
        throw Exception('Input file does not exist: $sanitizedInput');
      }

      await PathUtils.ensureOutputDirectory(tempPath);

      final session = await FFmpegKit.executeWithArguments([
        '-y',
        '-i',
        sanitizedInput,
        '-c',
        'copy',
        sanitizedOutput,
      ]);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
        return tempPath;
      }
      final logs = await session.getAllLogsAsString();
      throw Exception('Failed to create base video: $logs');
    }

    final filter = 'setpts=${1.0 / project.playbackSpeed}*PTS';
    if (Platform.isIOS) {
      final ffmpegCommand =
          '-i "$inputVideoPath" -filter_complex "$filter" -c:v libx264 -preset fast -crf 23 "$tempPath"';
      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
        return tempPath;
      }
      final logs = await session.getAllLogsAsString();
      throw Exception('Failed to create base video: $logs');
    }

    final sanitizedInput = PathUtils.sanitizePath(inputVideoPath);
    final sanitizedOutput = PathUtils.sanitizePath(tempPath);
    final inputFile = File(sanitizedInput);
    if (!await inputFile.exists()) {
      throw Exception('Input file does not exist: $sanitizedInput');
    }

    await PathUtils.ensureOutputDirectory(tempPath);

    final session = await FFmpegKit.executeWithArguments([
      '-y',
      '-i',
      sanitizedInput,
      '-filter_complex',
      filter,
      '-c:v',
      'libx264',
      '-preset',
      'ultrafast',
      '-crf',
      '23',
      '-movflags',
      '+faststart',
      sanitizedOutput,
    ]);
    final returnCode = await session.getReturnCode();

    if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
      return tempPath;
    }
    final logs = await session.getAllLogsAsString();
    throw Exception('Failed to create base video: $logs');
  }

  static double _mediaMsToExportSeconds(int mediaMs, double playbackSpeed) {
    final speed = playbackSpeed <= 0 ? 1.0 : playbackSpeed;
    return (mediaMs / 1000.0) / speed;
  }

  static String _overlayFilterComplex({
    double? enableStartSec,
    double? enableEndSec,
  }) {
    const base =
        '[1:v][0:v]scale=w=rw:h=rh[ovrl];[0:v][ovrl]overlay=0:0:format=auto';
    if (enableStartSec == null || enableEndSec == null) {
      return base;
    }
    return '$base:enable=\'between(t\\,${enableStartSec.toStringAsFixed(3)}\\,${enableEndSec.toStringAsFixed(3)})\'';
  }

  static Future<String> _applyPngOverlay(
    String inputPath,
    String pngPath, {
    double? enableStartSec,
    double? enableEndSec,
  }) async {
    if (!await File(pngPath).exists()) {
      return inputPath;
    }

    final appDocDir = await getApplicationDocumentsDirectory();
    final tempPath = p.join(
      appDocDir.path,
      'temp_overlay_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );
    final filterComplex = _overlayFilterComplex(
      enableStartSec: enableStartSec,
      enableEndSec: enableEndSec,
    );

    try {
      if (Platform.isIOS) {
        final ffmpegCommand = '-i "$inputPath" -i "$pngPath" '
            '-filter_complex "$filterComplex" '
            '-c:v libx264 -preset ultrafast -crf 23 -pix_fmt yuv420p "$tempPath"';

        final session = await FFmpegKit.execute(ffmpegCommand);
        final returnCode = await session.getReturnCode();

        if (returnCode != null && returnCode.isValueSuccess()) {
          return tempPath;
        }
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to apply overlay: $logs');
      }

      final sanitizedInput = PathUtils.sanitizePath(inputPath);
      final sanitizedPng = PathUtils.sanitizePath(pngPath);
      final sanitizedOutput = PathUtils.sanitizePath(tempPath);

      final inputFile = File(sanitizedInput);
      final pngFile = File(sanitizedPng);
      if (!await inputFile.exists() || !await pngFile.exists()) {
        return inputPath;
      }

      await PathUtils.ensureOutputDirectory(tempPath);

      final args = [
        '-y',
        '-i',
        sanitizedInput,
        '-i',
        sanitizedPng,
        '-filter_complex',
        filterComplex,
        '-c:v',
        'libx264',
        '-preset',
        'ultrafast',
        '-crf',
        '23',
        '-pix_fmt',
        'yuv420p',
        '-movflags',
        '+faststart',
        sanitizedOutput,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && returnCode.isValueSuccess()) {
        return tempPath;
      }
      final logs = await session.getAllLogsAsString();
      throw Exception('Failed to apply overlay: $logs');
    } catch (e) {
      return inputPath;
    }
  }

  static Future<String> applyExportOverlays(
    String inputPath, {
    String? watermarkPngPath,
    required List<ExportTextOverlay> textOverlays,
    required int videoDurationMilliseconds,
    required double playbackSpeed,
  }) async {
    var currentPath = inputPath;

    Future<void> advanceTo(String nextPath) async {
      if (nextPath == currentPath) return;
      if (currentPath != inputPath) {
        await cleanupTempFiles([currentPath]);
      }
      currentPath = nextPath;
    }

    if (watermarkPngPath != null) {
      await advanceTo(
        await _applyPngOverlay(currentPath, watermarkPngPath),
      );
    }

    for (final textOverlay in textOverlays) {
      double? enableStartSec;
      double? enableEndSec;
      if (!textOverlay.spansEntireVideo(videoDurationMilliseconds)) {
        enableStartSec = _mediaMsToExportSeconds(
          textOverlay.startTimeMilliseconds,
          playbackSpeed,
        );
        enableEndSec = _mediaMsToExportSeconds(
          textOverlay.resolveEndTimeMilliseconds(videoDurationMilliseconds),
          playbackSpeed,
        );
      }

      await advanceTo(
        await _applyPngOverlay(
          currentPath,
          textOverlay.pngPath,
          enableStartSec: enableStartSec,
          enableEndSec: enableEndSec,
        ),
      );
    }

    return currentPath;
  }

  static Future<void> addSoundToVideo(
    String videoPath,
    Project project,
    String outputPath,
  ) async {
    if (project.sound == null) {
      await File(videoPath).copy(outputPath);
      return;
    }

    final sound = project.sound!;
    final startTimeSeconds = sound.startTimeMilliseconds / 1000.0;

    if (Platform.isIOS) {
      final ffmpegCommand = '-i "$videoPath" -i "${sound.filePath}" '
          '-filter_complex "[1:a]atrim=start=$startTimeSeconds,asetpts=PTS-STARTPTS[a]" '
          '-map 0:v -map "[a]" -c:v copy -c:a aac -shortest "$outputPath"';

      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && !returnCode.isValueSuccess()) {
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to add sound: $logs');
      }
    } else {
      final sanitizedVideo = PathUtils.sanitizePath(videoPath);
      final sanitizedSound = PathUtils.sanitizePath(sound.filePath);
      final sanitizedOutput = PathUtils.sanitizePath(outputPath);

      final videoFile = File(sanitizedVideo);
      final soundFile = File(sanitizedSound);
      if (!await videoFile.exists() || !await soundFile.exists()) {
        throw Exception('Input file does not exist');
      }

      await PathUtils.ensureOutputDirectory(outputPath);

      final filterComplex =
          '[1:a]atrim=start=$startTimeSeconds,asetpts=PTS-STARTPTS[a]';
      final args = [
        '-y',
        '-i',
        sanitizedVideo,
        '-i',
        sanitizedSound,
        '-filter_complex',
        filterComplex,
        '-map',
        '0:v',
        '-map',
        '[a]',
        '-c:v',
        'copy',
        '-c:a',
        'aac',
        '-b:a',
        '128k',
        '-shortest',
        '-movflags',
        '+faststart',
        sanitizedOutput,
      ];

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();

      if (returnCode != null && !returnCode.isValueSuccess()) {
        final logs = await session.getAllLogsAsString();
        throw Exception('Failed to add sound: $logs');
      }
    }
  }

  static Future<void> cleanupTempFiles(List<String> filePaths) async {
    for (final path in filePaths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {}
    }
  }
}

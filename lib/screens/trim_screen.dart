// ignore_for_file: library_prefixes, empty_catches

import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get_thumbnail_video/index.dart' as GetThumbnail;
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:video_trimmer/video_trimmer.dart';

import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:licenta_ubb/models/models.dart';
import 'package:licenta_ubb/providers/project_provider.dart';
import 'package:licenta_ubb/screens/editor_screen.dart';
import 'package:licenta_ubb/services/ffmpeg_video_service.dart';

class TrimScreen extends StatefulWidget {
  final File file;

  const TrimScreen({
    super.key,
    required this.file,
  });

  @override
  State<TrimScreen> createState() => _TrimScreenState();
}

class _TrimScreenState extends State<TrimScreen> {
  final Trimmer _trimmer = Trimmer();
  double _startValue = 0.0;
  double _endValue = 0.0;
  bool _isPlaying = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVideo();
    });
  }

  Future<void> _loadVideo() async {
    try {
      if (Platform.isAndroid) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      await _trimmer.loadVideo(videoFile: widget.file);

      if (Platform.isAndroid) {
        await Future.delayed(const Duration(milliseconds: 200));
      }

      final videoDuration = _trimmer.videoPlayerController?.value.duration;
      setState(() {
        _endValue = videoDuration?.inMilliseconds.toDouble() ?? 0.0;
      });

      if (_trimmer.videoPlayerController != null) {
        try {
          await _trimmer.videoPlayerController!.setVolume(0.0);
        } catch (e) {}

        try {
          await _trimmer.videoPlayerController!.play();
        } catch (e) {}

        setState(() {
          _isPlaying = true;
        });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        toast(l10n.failedToLoadVideo);
      }
    }
  }

  Future<String?> _generateThumbnail(String videoPath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final thumbnailPath = '${directory.path}/thumbnails';

      final thumbnailDir = Directory(thumbnailPath);
      if (!await thumbnailDir.exists()) {
        await thumbnailDir.create(recursive: true);
      }

      final fileName = 'thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final fullThumbnailPath = '$thumbnailPath/$fileName';

      final xFile = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        imageFormat: GetThumbnail.ImageFormat.JPEG,
        maxHeight: 400,
        maxWidth: 400,
        quality: 90,
        timeMs: 1000,
      );

      final finalFile = await File(xFile.path).copy(fullThumbnailPath);
      return finalFile.path;
    } catch (e) {
      return null;
    }
  }

  Future<void> _processVideo() async {
    setState(() => _isProcessing = true);

    try {
      try {
        await _trimmer.videoPlayerController?.pause();
      } catch (_) {}

      if (Platform.isAndroid) {
        try {
          if (_trimmer.videoPlayerController == null) {
            await _trimmer.loadVideo(videoFile: widget.file);
            await Future.delayed(const Duration(milliseconds: 300));
          } else {
            await Future.delayed(const Duration(milliseconds: 200));
          }
          if (_trimmer.videoPlayerController == null) {
            throw Exception('Video controller failed to initialize on Android');
          }
        } catch (_) {}
      }

      final directory = await getApplicationDocumentsDirectory();
      String outputPath =
          '${directory.path}/trimmed_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final completer = Completer<String>();
      Timer? timeoutTimer;

      try {
        timeoutTimer = Timer(const Duration(seconds: 60), () {
          if (!completer.isCompleted) {
            completer.completeError(
              Exception('Video trimming timed out after 60 seconds'),
            );
          }
        });

        _trimmer.saveTrimmedVideo(
          startValue: _startValue,
          endValue: _endValue,
          onSave: (outputPathInitial) {
            timeoutTimer?.cancel();
            if (outputPathInitial != null && outputPathInitial.isNotEmpty) {
              if (!completer.isCompleted) {
                completer.complete(outputPathInitial);
              }
            } else if (!completer.isCompleted) {
              completer.completeError(
                Exception('Video trimming returned null or empty path'),
              );
            }
          },
        );

        outputPath = await completer.future;
      } catch (e) {
        timeoutTimer?.cancel();
        throw Exception('Failed to trim video: $e');
      }

      final outputFile = File(outputPath);
      if (!await outputFile.exists()) {
        throw Exception('Trimmed video file was not created');
      }

      final noAudioVideoPath =
          await FfmpegVideoService.removeAudioFromVideo(outputPath);
      final thumbnailPath = await _generateThumbnail(noAudioVideoPath);

      final project = ProjectFactory.createNewProject(
        videoPath: noAudioVideoPath,
        thumbnailPath: thumbnailPath,
      );

      if (mounted) {
        await context.read<ProjectProvider>().createProject(project);
      }

      HapticFeedback.lightImpact();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          CupertinoPageRoute(
            builder: (context) => EditorScreen(project: project),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: Text(l10n.error),
            content: Text(l10n.errorProcessingVideo),
            actions: [
              CupertinoDialogAction(
                child: Text(l10n.ok),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: CupertinoPageScaffold(
        backgroundColor: const Color.fromARGB(255, 8, 13, 39),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 70,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).pop();
                            },
                            child: const Icon(
                              CupertinoIcons.xmark,
                              color: CupertinoColors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.trim,
                          style: const TextStyle(
                            color: CupertinoColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: _isProcessing
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  if (_endValue - _startValue < 1000) {
                                    final l10n = AppLocalizations.of(context)!;
                                    toast(l10n.videoNeedsToBeAtLeast);
                                  } else {
                                    _processVideo();
                                  }
                                },
                          child: Container(
                            width: 70,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: FittedBox(
                                child: Text(
                                  AppLocalizations.of(context)!.next,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: CupertinoColors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 12),
                        child: VideoViewer(trimmer: _trimmer),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: TrimViewer(
                      editorProperties: const TrimEditorProperties(
                          circlePaintColor: Color(0xFFFFA500),
                          borderPaintColor: Color(0xFFFFA500),
                          scrubberPaintColor: Color(0xFFFFA500)),
                      trimmer: _trimmer,
                      viewerHeight: 60.0,
                      maxVideoLength: const Duration(seconds: 30),
                      viewerWidth: MediaQuery.of(context).size.width - 32,
                      onChangeStart: (value) =>
                          setState(() => _startValue = value),
                      onChangeEnd: (value) => setState(() => _endValue = value),
                      onChangePlaybackState: (value) =>
                          setState(() => _isPlaying = value),
                      areaProperties: TrimAreaProperties.edgeBlur(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () async {
                      HapticFeedback.selectionClick();
                      bool playbackState = await _trimmer.videoPlaybackControl(
                        startValue: _startValue,
                        endValue: _endValue,
                      );
                      setState(() => _isPlaying = playbackState);
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isPlaying
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        color: CupertinoColors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (_isProcessing)
              Positioned.fill(
                child: Container(
                  color: const Color.fromARGB(255, 24, 26, 32).withAlpha(235),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LoadingAnimationWidget.twoRotatingArc(
                          color: CupertinoColors.systemPurple,
                          size: 48,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          AppLocalizations.of(context)!.weAreTrimmingYourVideo,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            color: CupertinoColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _trimmer.dispose();
    super.dispose();
  }
}

// ignore_for_file: empty_catches

import 'dart:io';
import 'package:chewie/chewie.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:gal/gal.dart';
import 'package:video_player/video_player.dart';
import 'package:licenta_ubb/services/share_service.dart';

class PreviewScreen extends StatefulWidget {
  final String videoPath;

  const PreviewScreen({
    super.key,
    required this.videoPath,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isDownloading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _videoPlayerController = VideoPlayerController.file(File(widget.videoPath));
    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: false,
      looping: false,
      aspectRatio: _videoPlayerController.value.aspectRatio,
      allowFullScreen: false,
      allowMuting: false,
      showControls: true,
      cupertinoProgressColors: ChewieProgressColors(
        playedColor: CupertinoColors.activeBlue,
        handleColor: CupertinoColors.activeBlue,
        backgroundColor: CupertinoColors.systemGrey4,
        bufferedColor: CupertinoColors.systemGrey2,
      ),
      materialProgressColors: ChewieProgressColors(
        playedColor: CupertinoColors.activeBlue,
        handleColor: CupertinoColors.activeBlue,
        backgroundColor: CupertinoColors.systemGrey4,
        bufferedColor: CupertinoColors.systemGrey2,
      ),
    );

    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _downloadVideo() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      await Gal.putVideo(widget.videoPath);

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: Text(l10n.success),
            content: Text(l10n.videoSavedToGallery),
            actions: [
              CupertinoDialogAction(
                child: Text(l10n.ok),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        try {
          await ShareService.shareVideo(widget.videoPath, context);
        } catch (shareError) {}
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Future<void> _shareVideo(BuildContext buttonContext) async {
    await ShareService.shareVideo(widget.videoPath, buttonContext);
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color.fromARGB(255, 8, 13, 39),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isInitialized && _chewieController != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Chewie(controller: _chewieController!),
                      ),
                    )
                  : const Center(
                      child: CupertinoActivityIndicator(
                        color: CupertinoColors.white,
                        radius: 20,
                      ),
                    ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CupertinoButton(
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
          Text(
            AppLocalizations.of(context)!.preview,
            style: const TextStyle(
              color: CupertinoColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _isDownloading
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      _downloadVideo();
                    },
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: CupertinoColors.activeBlue,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: _isDownloading
                    ? const Center(
                        child: CupertinoActivityIndicator(
                          color: CupertinoColors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/downloads.png',
                            width: 22,
                            height: 22,
                            color: CupertinoColors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppLocalizations.of(context)!.download,
                            style: const TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Builder(
            builder: (buttonContext) {
              return CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _shareVideo(buttonContext),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: ImageIcon(
                      AssetImage('assets/share.png'),
                      color: CupertinoColors.black,
                      size: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ignore_for_file: empty_catches

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';

class AudioWaveformWidget extends StatefulWidget {
  final String audioPath;
  final Function()? onDelete;
  final int selectedStartPoint;
  final Function(int)? onStartPointChanged;

  const AudioWaveformWidget({
    super.key,
    required this.audioPath,
    this.onDelete,
    this.selectedStartPoint = 0,
    this.onStartPointChanged,
  });

  @override
  State<AudioWaveformWidget> createState() => _AudioWaveformWidgetState();
}

class _AudioWaveformWidgetState extends State<AudioWaveformWidget> {
  late PlayerController playerController;
  bool _isLoading = true;
  bool _isPlaying = false;
  bool _userIsSeeking = false;

  @override
  void initState() {
    super.initState();
    playerController = PlayerController();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await playerController.preparePlayer(
        path: widget.audioPath,
        shouldExtractWaveform: true,
      );

      playerController.onPlayerStateChanged.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.isPlaying;
          });
        }
      });

      playerController.onCompletion.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
        }
      });

      playerController.onCurrentDurationChanged.listen((position) {
        if (!mounted) return;

        if (!_userIsSeeking && !_isPlaying) {
          widget.onStartPointChanged?.call(position);
        }
      });

      if (widget.selectedStartPoint > 0) {
        await playerController.seekTo(widget.selectedStartPoint);
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void didUpdateWidget(AudioWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedStartPoint != widget.selectedStartPoint &&
        !_isPlaying) {
      _seekToStartPoint();
    }
  }

  Future<void> _seekToStartPoint() async {
    try {
      _userIsSeeking = true;
      await playerController.seekTo(widget.selectedStartPoint);
      await Future.delayed(const Duration(milliseconds: 100));
      _userIsSeeking = false;
    } catch (e) {
      _userIsSeeking = false;
    }
  }

  Future<void> _togglePlayPause() async {
    try {
      if (_isPlaying) {
        await playerController.pausePlayer();
      } else {
        if (widget.selectedStartPoint > 0) {
          await playerController.seekTo(widget.selectedStartPoint);
          await Future.delayed(const Duration(milliseconds: 50));
        }
        await playerController.startPlayer();
      }
    } catch (e) {}
  }

  String _formatTime(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString()}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _showDeleteDialog() {
    final l10n = AppLocalizations.of(context)!;
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(l10n.deleteSound),
        content: Text(l10n.deleteSoundConfirm),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: Text(l10n.delete),
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color.fromARGB(255, 255, 47, 116),
              Color.fromARGB(255, 253, 116, 0),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CupertinoActivityIndicator(
            color: CupertinoColors.white,
            radius: 12,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Text(
          AppLocalizations.of(context)!.pauseSoundToAdjustStartPoint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.7),
            shadows: const [
              Shadow(
                color: Colors.black12,
                offset: Offset(0, 1),
                blurRadius: 1,
              ),
            ],
          ),
        ),
        Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: AudioFileWaveforms(
                  size: Size(MediaQuery.of(context).size.width - 40, 80),
                  playerController: playerController,
                  waveformType: WaveformType.long,
                  enableSeekGesture: true,
                  playerWaveStyle: const PlayerWaveStyle(
                    fixedWaveColor: Colors.white30,
                    liveWaveColor: Colors.white,
                    spacing: 6,
                    showSeekLine: true,
                    seekLineColor: Color(0xFFFFD700),
                    seekLineThickness: 2,
                    waveThickness: 3,
                    scaleFactor: 50,
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white.withAlpha(51),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: GestureDetector(
                    onTap: _showDeleteDialog,
                    child: const Icon(
                      CupertinoIcons.delete,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: CupertinoColors.white.withAlpha(51),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _isPlaying
                          ? CupertinoIcons.pause_fill
                          : CupertinoIcons.play_fill,
                      color: CupertinoColors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          AppLocalizations.of(context)!
              .currentStartPoint(_formatTime(widget.selectedStartPoint)),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white.withAlpha(217),
            shadows: const [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

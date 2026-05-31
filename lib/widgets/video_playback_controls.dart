import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class VideoPlaybackControls extends StatefulWidget {
  final VideoPlayerController controller;
  final Color backgroundColor;

  const VideoPlaybackControls({
    super.key,
    required this.controller,
    this.backgroundColor = const Color.fromARGB(255, 8, 13, 39),
  });

  @override
  State<VideoPlaybackControls> createState() => _VideoPlaybackControlsState();
}

class _VideoPlaybackControlsState extends State<VideoPlaybackControls> {
  final GlobalKey _scrubberKey = GlobalKey();

  VideoPlayerController get _controller => widget.controller;

  bool get _isInitialized => _controller.value.isInitialized;

  void _togglePlayback() {
    if (!_isInitialized) return;
    HapticFeedback.lightImpact();
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
  }

  void _seekToProgress(double progress) {
    if (!_isInitialized) return;
    final clamped = progress.clamp(0.0, 1.0);
    final duration = _controller.value.duration;
    if (duration.inMilliseconds <= 0) return;
    _controller.seekTo(duration * clamped);
  }

  void _seekFromGlobalPosition(Offset globalPosition) {
    final renderBox =
        _scrubberKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    const horizontalPadding = 18.0;
    final localPosition = renderBox.globalToLocal(globalPosition);
    final trackWidth = renderBox.size.width - horizontalPadding * 2;
    if (trackWidth <= 0) return;

    final progress = (localPosition.dx - horizontalPadding) / trackWidth;
    _seekToProgress(progress);
  }

  void _seekToPositionFromTap(TapDownDetails details) {
    HapticFeedback.lightImpact();
    _seekFromGlobalPosition(details.globalPosition);
  }

  void _seekToPositionFromPanStart(DragStartDetails details) {
    _seekFromGlobalPosition(details.globalPosition);
  }

  void _seekToPositionFromPan(DragUpdateDetails details) {
    _seekFromGlobalPosition(details.globalPosition);
  }

  static String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        border: const Border(
          top: BorderSide(color: Color.fromARGB(255, 100, 100, 100), width: 0.25),
          bottom:
              BorderSide(color: Color.fromARGB(255, 100, 100, 100), width: 0.25),
        ),
      ),
      padding: const EdgeInsets.only(left: 4, right: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isInitialized ? _togglePlayback : null,
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller,
              builder: (context, value, child) {
                return Icon(
                  value.isPlaying
                      ? CupertinoIcons.pause_fill
                      : CupertinoIcons.play_fill,
                  color: CupertinoColors.white,
                  size: 22,
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: _buildVideoScrubber()),
          const SizedBox(width: 16),
          if (_isInitialized) _buildTimeDisplay(),
        ],
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _controller,
      builder: (context, value, child) {
        return Text(
          '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
          style: const TextStyle(
            color: CupertinoColors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }

  Widget _buildVideoScrubber() {
    if (!_isInitialized) {
      return Container(
        height: 6,
        decoration: BoxDecoration(
          color: CupertinoColors.systemGrey4.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(3),
        ),
      );
    }

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _controller,
      builder: (context, value, child) {
        final progress = value.duration.inMilliseconds > 0
            ? value.position.inMilliseconds / value.duration.inMilliseconds
            : 0.0;

        return SizedBox(
          key: _scrubberKey,
          height: 48,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const double horizontalPadding = 18;
              final double trackWidth =
                  constraints.maxWidth - horizontalPadding * 2;
              final double clampedProgress = progress.clamp(0.0, 1.0);
              final double thumbPosition = clampedProgress * trackWidth;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: _seekToPositionFromTap,
                onPanStart: _seekToPositionFromPanStart,
                onPanUpdate: _seekToPositionFromPan,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 15,
                        left: horizontalPadding,
                        right: horizontalPadding,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGrey4
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 15,
                        left: horizontalPadding,
                        child: Container(
                          height: 6,
                          width: thumbPosition,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 66, 53, 237),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: horizontalPadding + thumbPosition - 8,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: CupertinoColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: CupertinoColors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            border: Border.all(
                              color: const Color.fromARGB(255, 0, 0, 0)
                                  .withValues(alpha: 0.8),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

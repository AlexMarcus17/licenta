import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get_thumbnail_video/index.dart' as thumbnail;
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:licenta_ubb/models/report_frame.dart';
import 'package:licenta_ubb/services/report_pdf_service.dart';
import 'package:licenta_ubb/services/share_service.dart';
import 'package:licenta_ubb/widgets/report_drawing_overlay.dart';
import 'package:licenta_ubb/widgets/video_playback_controls.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class CreateReportScreen extends StatefulWidget {
  final String videoPath;

  const CreateReportScreen({
    super.key,
    required this.videoPath,
  });

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final GlobalKey _drawingCaptureKey = GlobalKey();
  late VideoPlayerController _controller;
  double _videoDisplayWidth = 0;
  double _videoDisplayHeight = 0;

  List<DrawStroke> _strokes = [];
  final List<ReportFrame> _reportFrames = [];
  DrawStroke? _activeStroke;
  bool _isCreatingReport = false;
  Color _selectedColor = CupertinoColors.black;

  static const List<Color> _paletteColors = [
    CupertinoColors.black,
    CupertinoColors.white,
    Color(0xFFFF3B30),
    Color(0xFFFF9500),
    Color(0xFFFFCC00),
    Color(0xFF34C759),
    Color(0xFF007AFF),
    Color(0xFF5856D6),
    Color(0xFFFF2D55),
  ];

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.file(File(widget.videoPath));
    await _controller.initialize();
    await _controller.pause();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDrawStart() {
    setState(() {
      _activeStroke = DrawStroke(color: _selectedColor, points: []);
    });
  }

  void _onDrawUpdate(Offset position) {
    if (_activeStroke == null) return;
    setState(() {
      _activeStroke = _activeStroke!.copyWith(
        points: [..._activeStroke!.points, position],
      );
    });
  }

  void _onDrawEnd() {
    if (_activeStroke == null || _activeStroke!.points.isEmpty) {
      setState(() => _activeStroke = null);
      return;
    }
    setState(() {
      _strokes.add(_activeStroke!);
      _activeStroke = null;
    });
  }

  Future<Uint8List?> _captureDrawingPngBytes() async {
    final boundary = _drawingCaptureKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final pixelRatio = MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<Uint8List?> _videoFrameAtPosition(
      int timeMs, int width, int height) async {
    final thumb = await VideoThumbnail.thumbnailFile(
      video: widget.videoPath,
      imageFormat: thumbnail.ImageFormat.PNG,
      timeMs: timeMs,
      maxWidth: width,
      maxHeight: height,
      quality: 100,
    );
    return File(thumb.path).readAsBytes();
  }

  Future<Uint8List?> _compositeFrameBytes({
    required Uint8List videoBytes,
    Uint8List? drawingBytes,
  }) async {
    final videoCodec = await ui.instantiateImageCodec(videoBytes);
    final videoFrame = await videoCodec.getNextFrame();
    final videoImage = videoFrame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(videoImage, Offset.zero, Paint());

    if (drawingBytes != null) {
      final drawingCodec = await ui.instantiateImageCodec(drawingBytes);
      final drawingFrame = await drawingCodec.getNextFrame();
      final drawingImage = drawingFrame.image;
      canvas.drawImageRect(
        drawingImage,
        Rect.fromLTWH(
          0,
          0,
          drawingImage.width.toDouble(),
          drawingImage.height.toDouble(),
        ),
        Rect.fromLTWH(
          0,
          0,
          videoImage.width.toDouble(),
          videoImage.height.toDouble(),
        ),
        Paint(),
      );
    }

    final picture = recorder.endRecording();
    final composed = await picture.toImage(
      videoImage.width,
      videoImage.height,
    );
    final byteData = await composed.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<({String path, int timeMs})?> _captureFramePng() async {
    if (_videoDisplayWidth <= 0 || _videoDisplayHeight <= 0) return null;

    try {
      final timeMs = _controller.value.position.inMilliseconds;
      final pixelRatio =
          MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
      final captureWidth = (_videoDisplayWidth * pixelRatio).round();
      final captureHeight = (_videoDisplayHeight * pixelRatio).round();

      final videoBytes = await _videoFrameAtPosition(
        timeMs,
        captureWidth,
        captureHeight,
      );
      if (videoBytes == null) return null;

      Uint8List? frameBytes = videoBytes;
      if (_strokes.isNotEmpty || _activeStroke != null) {
        final drawingBytes = await _captureDrawingPngBytes();
        if (drawingBytes != null) {
          frameBytes = await _compositeFrameBytes(
            videoBytes: videoBytes,
            drawingBytes: drawingBytes,
          );
        }
      }

      if (frameBytes == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/report_frame_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(filePath).writeAsBytes(frameBytes, flush: true);
      return (path: filePath, timeMs: timeMs);
    } catch (_) {
      return null;
    }
  }

  Future<void> _addToReport() async {
    if (!_controller.value.isInitialized) return;

    HapticFeedback.selectionClick();
    final wasPlaying = _controller.value.isPlaying;
    await _controller.pause();

    final capture = await _captureFramePng();
    if (!mounted) return;

    if (capture == null) {
      toast(AppLocalizations.of(context)!.reportFrameCaptureFailed);
      if (wasPlaying) _controller.play();
      return;
    }

    setState(() {
      _reportFrames.add(
        ReportFrame(imagePath: capture.path, timeMs: capture.timeMs),
      );
      _strokes = [];
      _activeStroke = null;
    });

    toast(
      AppLocalizations.of(context)!.reportFrameAdded(_reportFrames.length),
    );

    if (wasPlaying) _controller.play();
  }

  Future<void> _createAndShareReport() async {
    final l10n = AppLocalizations.of(context)!;

    if (_reportFrames.isEmpty) {
      toast(l10n.reportNoFrames);
      return;
    }

    HapticFeedback.selectionClick();
    setState(() => _isCreatingReport = true);

    try {
      final pdfPath =
          await ReportPdfService.createFromFrames(_reportFrames);
      if (!mounted) return;

      if (pdfPath == null) {
        toast(l10n.reportPdfFailed);
        return;
      }

      await ShareService.sharePdf(pdfPath, context);
    } finally {
      if (mounted) setState(() => _isCreatingReport = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CupertinoPageScaffold(
      backgroundColor: const Color.fromARGB(255, 8, 13, 39),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(l10n),
            _buildColorPicker(),
            Expanded(child: _buildVideoWithDrawing()),
            VideoPlaybackControls(controller: _controller),
            _buildAddToReportButton(l10n),
            _buildCreateReportButton(l10n),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).pop(_reportFrames);
            },
            child: const Icon(
              CupertinoIcons.back,
              color: CupertinoColors.white,
              size: 24,
            ),
          ),
          Text(
            l10n.createReport,
            style: const TextStyle(
              color: CupertinoColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              _reportFrames.isEmpty ? '' : '${_reportFrames.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CupertinoColors.systemGrey,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _paletteColors.map((color) {
            final isSelected = _selectedColor == color;
            final isWhite = color == CupertinoColors.white;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedColor = color);
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? (isWhite
                              ? CupertinoColors.activeBlue
                              : CupertinoColors.white)
                          : const Color.fromARGB(80, 255, 255, 255),
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildVideoWithDrawing() {
    if (!_controller.value.isInitialized) {
      return const Center(child: CupertinoActivityIndicator());
    }

    final videoSize = _controller.value.size;
    final aspectRatio = videoSize.width / videoSize.height;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double maxWidth = constraints.maxWidth;
            double maxHeight = constraints.maxHeight;

            double videoWidth;
            double videoHeight;
            if (aspectRatio > 1) {
              videoWidth = maxWidth;
              videoHeight = maxWidth / aspectRatio;
            } else {
              videoHeight = maxHeight;
              videoWidth = maxHeight * aspectRatio;
            }

            if (_videoDisplayWidth != videoWidth ||
                _videoDisplayHeight != videoHeight) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                setState(() {
                  _videoDisplayWidth = videoWidth;
                  _videoDisplayHeight = videoHeight;
                });
              });
            }

            return SizedBox(
              width: videoWidth,
              height: videoHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VideoPlayer(_controller),
                    RepaintBoundary(
                      key: _drawingCaptureKey,
                      child: ReportDrawingOverlay(
                        strokes: _strokes,
                        activeStroke: _activeStroke,
                        onPanStart: _onDrawStart,
                        onPanUpdate: _onDrawUpdate,
                        onPanEnd: _onDrawEnd,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAddToReportButton(AppLocalizations l10n) {
    return _buildActionButton(
      label: l10n.addToReport,
      onPressed: _controller.value.isInitialized ? _addToReport : null,
    );
  }

  Widget _buildCreateReportButton(AppLocalizations l10n) {
    final canCreate = _reportFrames.isNotEmpty && !_isCreatingReport;

    return _buildActionButton(
      label: _isCreatingReport ? l10n.creatingReport : l10n.createReport,
      onPressed: canCreate ? _createAndShareReport : null,
      showLoading: _isCreatingReport,
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback? onPressed,
    bool showLoading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: onPressed != null
                  ? const [
                      Color.fromARGB(255, 255, 47, 116),
                      Color.fromARGB(255, 253, 116, 0),
                    ]
                  : [
                      const Color.fromARGB(255, 255, 47, 116)
                          .withValues(alpha: 0.45),
                      const Color.fromARGB(255, 253, 116, 0)
                          .withValues(alpha: 0.45),
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 14),
            onPressed: onPressed,
            child: showLoading
                ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                : Text(
                    label,
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

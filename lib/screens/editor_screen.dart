// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:text_editor/text_editor.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:licenta_ubb/constants.dart';
import 'package:licenta_ubb/models/models.dart';
import 'package:licenta_ubb/models/model_converters.dart';
import 'package:licenta_ubb/providers/project_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:licenta_ubb/widgets/draggable_watermark.dart';
import 'package:licenta_ubb/widgets/video_playback_controls.dart';
import 'package:licenta_ubb/widgets/draggable_text.dart';
import 'package:licenta_ubb/widgets/audio_waveform_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:licenta_ubb/services/export_overlay.dart';
import 'package:licenta_ubb/services/video_export_service.dart';
import 'package:licenta_ubb/screens/preview_screen.dart';
import 'package:licenta_ubb/screens/create_report_screen.dart';
import 'package:licenta_ubb/widgets/text_timing_dialog.dart';
import 'dart:ui' as ui;

enum EditMode { speed, text, watermark, sound, report }

enum _OverlayExportCapture { none, watermarksOnly, singleText }

class EditorScreen extends StatefulWidget {
  final Project project;
  const EditorScreen({super.key, required this.project});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final GlobalKey _overlayRepaintKey = GlobalKey();
  int _soundStartPoint = 0;
  bool _isSoundImported = false;
  bool _isLoadingSound = false;
  String? _soundPath;
  final List<TextItem> _textItems = [];
  final List<WatermarkItem> _watermarkItems = [];
  bool _isExporting = false;
  _OverlayExportCapture _overlayExportCapture = _OverlayExportCapture.none;
  String? _overlayExportTextId;
  late VideoPlayerController _controller;
  late PageController _pageController;
  late Project _currentProject;

  EditMode _currentMode = EditMode.speed;
  double _playbackSpeed = 1.0;

  static const List<double> _availablePlaybackSpeeds =
      AppConstants.availablePlaybackSpeeds;

  @override
  void initState() {
    super.initState();
    _currentProject = widget.project;
    _playbackSpeed = widget.project.playbackSpeed;
    _pageController = PageController(initialPage: EditMode.speed.index);
    _loadProjectData();
    _initializeVideo();
  }

  void _loadProjectData() {
    _textItems.clear();
    _textItems.addAll(widget.project.texts
        .map((projectText) =>
            ModelConverters.projectTextItemToTextItem(projectText))
        .toList());

    _watermarkItems.clear();
    _watermarkItems.addAll(widget.project.watermarks
        .map((projectWatermark) =>
            ModelConverters.projectWatermarkItemToWatermarkItem(
                projectWatermark))
        .toList());

    if (widget.project.sound != null) {
      _soundPath = widget.project.sound!.filePath;
      _soundStartPoint = widget.project.sound!.startTimeMilliseconds;
      _isSoundImported = true;
    }
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.file(File(_currentProject.videoPath));
    await _controller.initialize();
    _controller.setLooping(true);
    _controller.setPlaybackSpeed(_playbackSpeed);
    setState(() {});
    _controller.play();
  }

  void _changeSpeed(bool increase) {
    int index = _availablePlaybackSpeeds.indexOf(_playbackSpeed);
    int newIndex = index + (increase ? 1 : -1);
    if (newIndex < 0 || newIndex >= _availablePlaybackSpeeds.length) return;

    setState(() {
      _playbackSpeed = _availablePlaybackSpeeds[newIndex];
      _controller.setPlaybackSpeed(_playbackSpeed);
    });

    context.read<ProjectProvider>().updateProjectPlaybackSpeed(
          widget.project.id,
          _playbackSpeed,
        );
  }

  TextItem? _selectedTextItem;
  WatermarkItem? _selectedWatermarkItem;

  Future<void> _addWatermarkItem() async {
    HapticFeedback.selectionClick();

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null || !mounted) return;

      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';
      final permanentPath = '${appDir.path}/$fileName';
      await File(pickedFile.path).copy(permanentPath);

      if (!mounted) return;

      setState(() {
        final newWatermark = WatermarkItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          imagePath: permanentPath,
          isCustom: true,
          position: const Offset(50, 50),
          rotation: 0.0,
          scale: 1.0,
        );
        _watermarkItems.add(newWatermark);
        _selectedWatermarkItem = newWatermark;
        _selectedTextItem = null;
      });

      final projectWatermarkItem =
          ModelConverters.watermarkItemToProjectWatermarkItem(
              _watermarkItems.last);
      context
          .read<ProjectProvider>()
          .addWatermarkToProject(widget.project.id, projectWatermarkItem);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('permission') ||
          errorString.contains('denied') ||
          errorString.contains('access')) {
        toast(l10n.permissionDenied);
      }
    }
  }

  void _updateWatermarkItem(WatermarkItem oldItem, WatermarkItem newItem) {
    setState(() {
      final index = _watermarkItems.indexOf(oldItem);
      if (index != -1) {
        _watermarkItems[index] = newItem;
        if (_selectedWatermarkItem == oldItem) {
          _selectedWatermarkItem = newItem;
        }
      }
    });

    final projectWatermarkItem =
        ModelConverters.watermarkItemToProjectWatermarkItem(newItem);
    context
        .read<ProjectProvider>()
        .updateWatermarkInProject(widget.project.id, projectWatermarkItem);
  }

  void _deleteWatermarkItem(WatermarkItem item) {
    setState(() {
      _watermarkItems.remove(item);
      if (_selectedWatermarkItem == item) {
        _selectedWatermarkItem = null;
      }
    });

    final watermarkId = item.id ?? item.hashCode.toString();
    context
        .read<ProjectProvider>()
        .removeWatermarkFromProject(widget.project.id, watermarkId);
  }

  void _selectWatermarkItem(WatermarkItem item) {
    setState(() {
      _selectedWatermarkItem = _selectedWatermarkItem == item ? null : item;
      _selectedTextItem = null;
    });
  }

  Future<void> _importSound() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _isLoadingSound = true;
        });

        final tempFilePath = result.files.single.path!;

        final directory = await getApplicationDocumentsDirectory();
        final soundDir = Directory('${directory.path}/sound');
        if (!await soundDir.exists()) {
          await soundDir.create(recursive: true);
        }

        final fileName =
            'sound_${DateTime.now().millisecondsSinceEpoch}.${tempFilePath.split('.').last}';
        final permanentPath = '${soundDir.path}/$fileName';

        await File(tempFilePath).copy(permanentPath);

        setState(() {
          _soundPath = permanentPath;
          _isSoundImported = true;
          _isLoadingSound = false;
        });

        final projectSound = ProjectSound(
          filePath: permanentPath,
          startTimeMilliseconds: _soundStartPoint,
        );
        context
            .read<ProjectProvider>()
            .updateProjectSound(widget.project.id, projectSound);
      }
    } catch (e) {
      setState(() {
        _isLoadingSound = false;
      });

      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: Text(AppLocalizations.of(context)!.error),
            content: Text(AppLocalizations.of(context)!.failedToImportSound),
            actions: [
              CupertinoDialogAction(
                child: Text(AppLocalizations.of(context)!.ok),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      }
    }
  }

  void _addTextItem() {
    final videoDurationMs = _controller.value.isInitialized
        ? _controller.value.duration.inMilliseconds
        : 0;

    setState(() {
      final newItem = TextItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '',
        position: const Offset(50, 50),
        style: const TextStyle(
          color: CupertinoColors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              offset: Offset(1, 1),
              blurRadius: 3,
              color: CupertinoColors.black,
            ),
          ],
        ),
        textAlign: TextAlign.center,
        rotation: 0.0,
        startTimeMilliseconds: 0,
        endTimeMilliseconds: videoDurationMs > 0
            ? videoDurationMs
            : kTextEndTimeUseVideoDuration,
      );
      _textItems.add(newItem);
    });
    _editTextItem(_textItems.last);
  }

  Future<void> _showTextTimeDialog(TextItem item) async {
    if (!_controller.value.isInitialized) return;

    final videoDurationMs = _controller.value.duration.inMilliseconds;
    final result = await showTextTimingDialog(
      context: context,
      initialStartMs: item.startTimeMilliseconds,
      initialEndMs: item.resolveEndTimeMilliseconds(videoDurationMs),
      videoDurationMs: videoDurationMs,
    );

    if (result == null || !mounted) return;

    _updateTextItem(
      item,
      item.copyWith(
        startTimeMilliseconds: result.startTimeMilliseconds,
        endTimeMilliseconds: result.endTimeMilliseconds,
      ),
    );
  }

  void _updateTextItem(TextItem oldItem, TextItem newItem) {
    setState(() {
      final index = _textItems.indexOf(oldItem);
      if (index != -1) {
        _textItems[index] = newItem;
        if (_selectedTextItem == oldItem) {
          _selectedTextItem = newItem;
        }
      }
    });

    final projectTextItem = ModelConverters.textItemToProjectTextItem(newItem);
    context
        .read<ProjectProvider>()
        .updateTextInProject(widget.project.id, projectTextItem);
  }

  void _deleteTextItem(TextItem item) {
    setState(() {
      _textItems.remove(item);
      if (_selectedTextItem == item) {
        _selectedTextItem = null;
      }
    });

    final textId = item.id ?? item.hashCode.toString();
    context
        .read<ProjectProvider>()
        .removeTextFromProject(widget.project.id, textId);
  }

  void _selectTextItem(TextItem item) {
    setState(() {
      _selectedTextItem = _selectedTextItem == item ? null : item;
      _selectedWatermarkItem = null;
    });
  }

  void _deselectAll() {
    if (_selectedTextItem != null || _selectedWatermarkItem != null) {
      setState(() {
        _selectedTextItem = null;
        _selectedWatermarkItem = null;
      });
    }
  }

  Future<String?> captureOverlayCompositeAsPng() async {
    try {
      final boundary = _overlayRepaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final pixelRatio =
          MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final bytes = byteData.buffer.asUint8List();
      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/overlay_capture_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      return filePath;
    } catch (e) {
      return null;
    }
  }

  Future<String?> _captureOverlayForExport({
    required _OverlayExportCapture mode,
    String? textId,
  }) async {
    _deselectAll();
    setState(() {
      _overlayExportCapture = mode;
      _overlayExportTextId = textId;
    });
    await WidgetsBinding.instance.endOfFrame;
    final path = await captureOverlayCompositeAsPng();
    if (mounted) {
      setState(() {
        _overlayExportCapture = _OverlayExportCapture.none;
        _overlayExportTextId = null;
      });
    }
    return path;
  }

  Future<({
    String? watermarkPath,
    List<ExportTextOverlay> textOverlays,
  })> _captureExportOverlays(Project project) async {
    String? watermarkPath;
    if (project.watermarks.isNotEmpty) {
      watermarkPath = await _captureOverlayForExport(
        mode: _OverlayExportCapture.watermarksOnly,
      );
    }

    final textOverlays = <ExportTextOverlay>[];
    for (final projectText in project.texts) {
      final pngPath = await _captureOverlayForExport(
        mode: _OverlayExportCapture.singleText,
        textId: projectText.id,
      );
      if (pngPath == null) continue;
      textOverlays.add(
        ExportTextOverlay(
          pngPath: pngPath,
          startTimeMilliseconds: projectText.startTimeMilliseconds,
          endTimeMilliseconds: projectText.endTimeMilliseconds,
        ),
      );
    }

    return (watermarkPath: watermarkPath, textOverlays: textOverlays);
  }

  void _editTextItem(TextItem item) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      transitionDuration: const Duration(
        milliseconds: 400,
      ),
      pageBuilder: (_, __, ___) {
        return Localizations(
          locale: const Locale('en'),
          delegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          child: Material(
            color: Colors.black.withValues(alpha: 0.4),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: TextEditor(
                  fonts: AppConstants.fontNames,
                  text: item.text,
                  textStyle: item.style,
                  textAlingment: item.textAlign,
                  minFontSize: 10,
                  paletteColors: const [
                    Colors.black,
                    Colors.white,
                    Colors.deepPurple,
                    Colors.orange,
                    Colors.blue,
                    Colors.red,
                    Colors.green,
                    Colors.yellow,
                    Colors.pink,
                    Colors.amber,
                    Colors.brown,
                    Colors.grey,
                    Colors.indigo,
                    Colors.lightBlue,
                    Colors.blueAccent,
                    Colors.deepPurpleAccent,
                    Colors.deepOrangeAccent,
                    Colors.yellowAccent,
                    Colors.tealAccent,
                    Colors.teal,
                    Colors.deepOrange,
                    Colors.blueGrey,
                    Colors.lightGreen,
                    Colors.lime,
                    Colors.cyanAccent,
                  ],
                  decoration: EditorDecoration(
                    doneButton:
                        const Icon(Icons.close, color: Colors.white, size: 27),
                  ),
                  onEditCompleted: (style, align, text) {
                    setState(() {
                      if (text.trim().isEmpty) {
                        _deleteTextItem(item);
                      } else {
                        final updatedItem = item.copyWith(
                            style: style, textAlign: align, text: text);
                        _updateTextItem(item, updatedItem);

                        if (item.text.isEmpty && text.trim().isNotEmpty) {
                          final projectTextItem =
                              ModelConverters.textItemToProjectTextItem(
                                  updatedItem);
                          context.read<ProjectProvider>().addTextToProject(
                              widget.project.id, projectTextItem);
                        }
                      }
                    });
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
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
                  _buildHeader(),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(child: _buildVideoPlayer()),
                              VideoPlaybackControls(
                                controller: _controller,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 150, child: _buildPageView()),
                      ],
                    ),
                  ),
                  _buildNavBar(),
                ],
              ),
            ),
            if (_isExporting)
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
                          AppLocalizations.of(context)!.weAreCreatingYourVideo,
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
            child: const Icon(CupertinoIcons.xmark,
                color: CupertinoColors.white, size: 24),
          ),
          Text(
            AppLocalizations.of(context)!.editor,
            style: const TextStyle(
              color: CupertinoColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isExporting
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    _exportVideo();
                  },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9500), Color(0xFFFF3B30)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: ImageIcon(
                  AssetImage('assets/export.png'),
                  color: CupertinoColors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (!_controller.value.isInitialized) {
      return const Center(child: CupertinoActivityIndicator());
    }

    final videoSize = _controller.value.size;
    final aspectRatio = videoSize.width / videoSize.height;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double maxWidth = constraints.maxWidth;
            double maxHeight = constraints.maxHeight;

            double videoWidth, videoHeight;
            if (aspectRatio > 1) {
              videoWidth = maxWidth;
              videoHeight = maxWidth / aspectRatio;
            } else {
              videoHeight = maxHeight;
              videoWidth = maxHeight * aspectRatio;
            }

            return SizedBox(
              width: videoWidth,
              height: videoHeight,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: VideoPlayer(_controller),
                  ),
                  Positioned.fill(
                    child: RepaintBoundary(
                      key: _overlayRepaintKey,
                      child: GestureDetector(
                        onTap: _deselectAll,
                        behavior: HitTestBehavior.translucent,
                        child: ClipRect(
                          child: ValueListenableBuilder<VideoPlayerValue>(
                            valueListenable: _controller,
                            builder: (context, videoValue, child) {
                              final positionMs =
                                  videoValue.position.inMilliseconds;
                              final durationMs =
                                  videoValue.duration.inMilliseconds;

                              return Stack(
                                children: [
                                  ..._textItems.map((textItem) {
                                    if (_overlayExportCapture ==
                                        _OverlayExportCapture.watermarksOnly) {
                                      return const SizedBox.shrink();
                                    }
                                    if (_overlayExportCapture ==
                                        _OverlayExportCapture.singleText) {
                                      if (textItem.id != _overlayExportTextId) {
                                        return const SizedBox.shrink();
                                      }
                                    } else if (!textItem.isVisibleAt(
                                      positionMs,
                                      durationMs,
                                    )) {
                                      return const SizedBox.shrink();
                                    }

                                    return DraggableTextWidget(
                                      key: ValueKey(textItem.id),
                                      textItem: textItem,
                                      isSelected: _selectedTextItem == textItem,
                                      onUpdate: (updatedItem) =>
                                          _updateTextItem(
                                              textItem, updatedItem),
                                      onDelete: _deleteTextItem,
                                      onEdit: _editTextItem,
                                      onTimeEdit: _showTextTimeDialog,
                                      onSelect: () => _selectTextItem(textItem),
                                    );
                                  }),
                                  ..._watermarkItems.map((watermarkItem) {
                                    if (_overlayExportCapture ==
                                        _OverlayExportCapture.singleText) {
                                      return const SizedBox.shrink();
                                    }

                                    return DraggableWatermarkWidget(
                                      key: ValueKey(watermarkItem.hashCode),
                                      watermarkItem: watermarkItem,
                                      isSelected: _selectedWatermarkItem ==
                                          watermarkItem,
                                      onUpdate: (updatedItem) =>
                                          _updateWatermarkItem(
                                              watermarkItem, updatedItem),
                                      onDelete: _deleteWatermarkItem,
                                      onSelect: () =>
                                          _selectWatermarkItem(watermarkItem),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildSpeedEditor(),
        _buildTextEditor(),
        _buildWatermarkEditor(),
        _buildSoundEditor(),
        _buildReportEditor(),
      ],
    );
  }

  Widget _buildTextEditor() {
    return Center(
      child: SizedBox(
        width: 220,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            onPressed: () {
              HapticFeedback.selectionClick();
              _addTextItem();
            },
            child: FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/addtext.png',
                    width: 23,
                    height: 23,
                    color: CupertinoColors.white,
                  ),
                  const SizedBox(width: 10),
                  FittedBox(
                      child: Text(
                    AppLocalizations.of(context)!.addNewText,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _deleteSound() {
    setState(() {
      _soundPath = null;
      _isSoundImported = false;
      _soundStartPoint = 0;
    });

    context.read<ProjectProvider>().updateProjectSound(widget.project.id, null);
  }

  void _onSoundStartPointChanged(int startPoint) {
    setState(() {
      _soundStartPoint = startPoint;
    });

    if (_soundPath != null) {
      final projectSound = ProjectSound(
        filePath: _soundPath!,
        startTimeMilliseconds: startPoint,
      );
      context
          .read<ProjectProvider>()
          .updateProjectSound(widget.project.id, projectSound);
    }
  }

  Future<void> _exportVideo() async {
    setState(() => _isExporting = true);

    try {
      final currentProject =
          context.read<ProjectProvider>().getProject(widget.project.id);
      if (currentProject == null) {
        throw Exception(AppLocalizations.of(context)!.projectNotFound);
      }

      if (!_controller.value.isInitialized) {
        throw Exception(AppLocalizations.of(context)!.failedToLoadVideo);
      }

      final videoDurationMs = _controller.value.duration.inMilliseconds;
      final overlays = await _captureExportOverlays(currentProject);

      final exportedVideoPath = await VideoExportService.generateFinalVideo(
        currentProject,
        watermarkOverlayPath: overlays.watermarkPath,
        textOverlays: overlays.textOverlays,
        videoDurationMilliseconds: videoDurationMs,
      );

      HapticFeedback.lightImpact();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          CupertinoPageRoute(
            builder: (context) => PreviewScreen(videoPath: exportedVideoPath),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: Text(l10n.exportFailed),
            content: Text(l10n.failedToExportVideo),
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
        setState(() => _isExporting = false);
      }
    }
  }

  Widget _buildSoundEditor() {
    if (_isLoadingSound) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(
              color: CupertinoColors.white,
              radius: 20,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.extractingWaveforms,
              style: const TextStyle(
                color: CupertinoColors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (_isSoundImported && _soundPath != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Row(
            children: [
              Expanded(
                child: AudioWaveformWidget(
                  audioPath: _soundPath!,
                  onDelete: _deleteSound,
                  selectedStartPoint: _soundStartPoint,
                  onStartPointChanged: _onSoundStartPointChanged,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Center(
        child: SizedBox(
          width: 220,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color.fromARGB(255, 255, 47, 116),
                  Color.fromARGB(255, 253, 116, 0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
              onPressed: () {
                HapticFeedback.selectionClick();
                _importSound();
              },
              child: FittedBox(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/addsound.png',
                      width: 23,
                      height: 23,
                      color: CupertinoColors.white,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          CupertinoIcons.music_note,
                          color: CupertinoColors.white,
                          size: 24,
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    FittedBox(
                        child: Text(
                      AppLocalizations.of(context)!.importSound,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildReportEditor() {
    return Center(
      child: SizedBox(
        width: 220,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (context) => CreateReportScreen(
                    videoPath: _currentProject.videoPath,
                  ),
                ),
              );
            },
            child: FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/createreport.png',
                    width: 23,
                    height: 23,
                    color: CupertinoColors.white,
                  ),
                  const SizedBox(width: 10),
                  FittedBox(
                    child: Text(
                      AppLocalizations.of(context)!.createReport,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWatermarkEditor() {
    return Center(
      child: SizedBox(
        width: 220,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 255, 47, 116),
                Color.fromARGB(255, 253, 116, 0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
            onPressed: () {
              HapticFeedback.selectionClick();
              _addWatermarkItem();
            },
            child: FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/addwatermark.png',
                    width: 23,
                    height: 23,
                    color: CupertinoColors.white,
                  ),
                  const SizedBox(width: 10),
                  FittedBox(
                    child: Text(
                      AppLocalizations.of(context)!.addWatermark,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedEditor() {
    return Center(
      child: _buildCounterBox(
        AppLocalizations.of(context)!.speed,
        '${_playbackSpeed}x',
        () => _changeSpeed(false),
        () => _changeSpeed(true),
      ),
    );
  }

  Widget _buildCounterBox(
      String title, String value, VoidCallback onMinus, VoidCallback onPlus) {
    return Container(
      width: 160,
      height: 90,
      padding: const EdgeInsets.only(top: 12, bottom: 0),
      decoration: BoxDecoration(
        color: const Color.fromARGB(18, 255, 255, 255),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color.fromARGB(255, 255, 255, 255),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onMinus();
                },
                child: const Icon(
                  CupertinoIcons.minus_circle,
                  color: CupertinoColors.systemPink,
                  size: 26,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onPlus();
                },
                child: const Icon(
                  CupertinoIcons.plus_circle,
                  color: CupertinoColors.systemPink,
                  size: 26,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _barIconForMode(EditMode mode) {
    switch (mode) {
      case EditMode.speed:
        return 'assets/bar1.png';
      case EditMode.text:
        return 'assets/bar3.png';
      case EditMode.watermark:
        return 'assets/bar4.png';
      case EditMode.sound:
        return 'assets/bar5.png';
      case EditMode.report:
        return 'assets/bar2.png';
    }
  }

  String _getModeLabel(EditMode mode, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (mode) {
      case EditMode.speed:
        return l10n.speed;
      case EditMode.text:
        return l10n.textLabel;
      case EditMode.watermark:
        return l10n.watermarkLabel;
      case EditMode.sound:
        return l10n.soundLabel;
      case EditMode.report:
        return l10n.reportLabel;
    }
  }

  Widget _buildNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 2, left: 20, right: 20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 45, 45, 49),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: EditMode.values.map((mode) {
          return _buildNavBarItem(
              _barIconForMode(mode), 24, _getModeLabel(mode, context), mode);
        }).toList(),
      ),
    );
  }

  Widget _buildNavBarItem(
      String iconPath, double size, String label, EditMode mode) {
    bool isSelected = _currentMode == mode;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _currentMode = mode;
          _pageController.animateToPage(
            mode.index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: size,
            height: size,
            color: isSelected ? const Color(0xFFFF2D55) : CupertinoColors.white,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color:
                  isSelected ? const Color(0xFFFF2D55) : CupertinoColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

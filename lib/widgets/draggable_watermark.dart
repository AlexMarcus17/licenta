import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

class WatermarkItem {
  final String? id;
  final bool isCustom;
  final String imagePath;
  final Offset position;
  final double rotation;
  final double scale;

  WatermarkItem({
    this.id,
    required this.isCustom,
    required this.imagePath,
    required this.position,
    this.rotation = 0.0,
    this.scale = 1.0,
  });

  WatermarkItem copyWith({
    String? id,
    bool? isCustom,
    String? imagePath,
    Offset? position,
    double? rotation,
    double? scale,
  }) {
    return WatermarkItem(
      id: id ?? this.id,
      isCustom: isCustom ?? this.isCustom,
      imagePath: imagePath ?? this.imagePath,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
    );
  }
}

class DraggableWatermarkWidget extends StatefulWidget {
  final WatermarkItem watermarkItem;
  final Function(WatermarkItem) onUpdate;
  final Function(WatermarkItem) onDelete;
  final bool isSelected;
  final Function() onSelect;
  final double watermarkSize;

  const DraggableWatermarkWidget({
    required this.watermarkItem,
    required this.onUpdate,
    required this.onDelete,
    required this.isSelected,
    required this.onSelect,
    this.watermarkSize = 80.0,
    super.key,
  });

  @override
  State<DraggableWatermarkWidget> createState() => _DraggableWatermarkWidgetState();
}

class _DraggableWatermarkWidgetState extends State<DraggableWatermarkWidget> {

  bool _isDragging = false;
  bool _isRotating = false;
  bool _isScaling = false;

  late Offset _currentPosition;
  late double _currentRotation;
  late double _currentScale;

  Offset? _lastGlobalPanPosition;

  final GlobalKey _watermarkContainerKey = GlobalKey();

  double _startAngle = 0.0;
  double _startRotation = 0.0;
  double _startDistance = 0.0;
  double _startScale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.watermarkItem.position;
    _currentRotation = widget.watermarkItem.rotation;
    _currentScale = widget.watermarkItem.scale;
  }

  @override
  void didUpdateWidget(DraggableWatermarkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging &&
        oldWidget.watermarkItem.position != widget.watermarkItem.position) {
      _currentPosition = widget.watermarkItem.position;
    }
    if (!_isRotating &&
        oldWidget.watermarkItem.rotation != widget.watermarkItem.rotation) {
      _currentRotation = widget.watermarkItem.rotation;
    }
    if (!_isScaling &&
        oldWidget.watermarkItem.scale != widget.watermarkItem.scale) {
      _currentScale = widget.watermarkItem.scale;
    }
  }

  void _onWatermarkPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
    _lastGlobalPanPosition = details.globalPosition;
  }

  void _onWatermarkPanUpdate(DragUpdateDetails details) {
    if (_isDragging) {
      if (_lastGlobalPanPosition != null) {
        final Offset globalDelta =
            details.globalPosition - _lastGlobalPanPosition!;
        _lastGlobalPanPosition = details.globalPosition;
        setState(() {
          _currentPosition += globalDelta;
        });
      }
    }
  }

  void _onWatermarkPanEnd(DragEndDetails details) {
    if (_isDragging) {
      setState(() {
        _isDragging = false;
      });
      _lastGlobalPanPosition = null;
      widget.onUpdate(widget.watermarkItem.copyWith(position: _currentPosition));
    }
  }

  void _onRotationStart(DragStartDetails details) {
    setState(() {
      _isRotating = true;
    });
    final RenderBox? renderBox =
        _watermarkContainerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final center =
          renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

      _startAngle = math.atan2(
        details.globalPosition.dy - center.dy,
        details.globalPosition.dx - center.dx,
      );
      _startRotation = _currentRotation;
    }
  }

  void _onRotationUpdate(DragUpdateDetails details) {
    if (_isRotating) {
      final RenderBox? renderBox =
          _watermarkContainerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final size = renderBox.size;
        final center =
            renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

        final currentAngle = math.atan2(
          details.globalPosition.dy - center.dy,
          details.globalPosition.dx - center.dx,
        );

        final angleDelta = currentAngle - _startAngle;

        setState(() {
          _currentRotation = _startRotation + angleDelta;
        });
      }
    }
  }

  void _onRotationEnd(DragEndDetails details) {
    if (_isRotating) {
      setState(() {
        _isRotating = false;
      });
      widget.onUpdate(widget.watermarkItem.copyWith(rotation: _currentRotation));
    }
  }

  void _onScaleStart(DragStartDetails details) {
    setState(() {
      _isScaling = true;
    });
    final RenderBox? renderBox =
        _watermarkContainerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final center =
          renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

      _startDistance = math.sqrt(
        math.pow(details.globalPosition.dx - center.dx, 2) +
            math.pow(details.globalPosition.dy - center.dy, 2),
      );
      _startScale = _currentScale;
    }
  }

  void _onScaleUpdate(DragUpdateDetails details) {
    if (_isScaling) {
      final RenderBox? renderBox =
          _watermarkContainerKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final size = renderBox.size;
        final center =
            renderBox.localToGlobal(Offset(size.width / 2, size.height / 2));

        final currentDistance = math.sqrt(
          math.pow(details.globalPosition.dx - center.dx, 2) +
              math.pow(details.globalPosition.dy - center.dy, 2),
        );

        if (_startDistance > 0) {

          final scaleFactor = currentDistance / _startDistance;
          final newScale = _startScale * scaleFactor;

          final clampedScale = math.max(0.3, math.min(3.0, newScale));

          setState(() {
            _currentScale = clampedScale;
          });
        }
      }
    }
  }

  void _onScaleEnd(DragEndDetails details) {
    if (_isScaling) {
      setState(() {
        _isScaling = false;
      });
      widget.onUpdate(widget.watermarkItem.copyWith(scale: _currentScale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = widget.watermarkSize * _currentScale;

    return Positioned(
      left: _currentPosition.dx,
      top: _currentPosition.dy,
      child: Transform.rotate(
        angle: _currentRotation,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: GestureDetector(
                onTap: widget.onSelect,
                onPanStart: _onWatermarkPanStart,
                onPanUpdate: _onWatermarkPanUpdate,
                onPanEnd: _onWatermarkPanEnd,
                child: Container(
                  key: _watermarkContainerKey,
                  width: effectiveSize,
                  height: effectiveSize,
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        )
                      : BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed.withOpacity(0),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: widget.watermarkItem.isCustom
                        ? Image.file(
                            File(widget.watermarkItem.imagePath),
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                color: CupertinoColors.systemGrey5,
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  color: CupertinoColors.systemGrey2,
                                ),
                              );
                            },
                          )
                        : Image.asset(
                            widget.watermarkItem.imagePath,
                            width: effectiveSize,
                            height: effectiveSize,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: effectiveSize,
                                height: effectiveSize,
                                color: CupertinoColors.systemGrey5,
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  color: CupertinoColors.systemGrey2,
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),

            if (widget.isSelected)
              Positioned(
                top: 0,
                left: 0,
                child: GestureDetector(
                  onPanStart: _onRotationStart,
                  onPanUpdate: _onRotationUpdate,
                  onPanEnd: _onRotationEnd,
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.rotate_right,
                  ),
                ),
              ),

            if (widget.isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => widget.onDelete(widget.watermarkItem),
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.xmark,
                  ),
                ),
              ),

            if (widget.isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onPanStart: _onScaleStart,
                  onPanUpdate: _onScaleUpdate,
                  onPanEnd: _onScaleEnd,
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.resize,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle({
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 27,
      height: 27,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withAlpha(77),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: icon == CupertinoIcons.resize
          ? Transform.rotate(
              angle: math.pi / 2,
              child: Icon(icon,
                  size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
            )
          : Icon(icon, size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
    );
  }
}

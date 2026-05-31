import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

import 'package:licenta_ubb/models/project_text_item.dart';

class TextItem {
  final String? id;
  final String text;
  final Offset position;
  final TextStyle style;
  final TextAlign textAlign;
  final double rotation;
  final int startTimeMilliseconds;
  final int endTimeMilliseconds;

  TextItem({
    this.id,
    required this.text,
    required this.position,
    required this.style,
    required this.textAlign,
    this.rotation = 0.0,
    this.startTimeMilliseconds = 0,
    this.endTimeMilliseconds = kTextEndTimeUseVideoDuration,
  });

  int resolveEndTimeMilliseconds(int videoDurationMilliseconds) {
    if (endTimeMilliseconds == kTextEndTimeUseVideoDuration) {
      return videoDurationMilliseconds;
    }
    return endTimeMilliseconds;
  }

  bool isVisibleAt(int positionMilliseconds, int videoDurationMilliseconds) {
    final endMs = resolveEndTimeMilliseconds(videoDurationMilliseconds);
    return positionMilliseconds >= startTimeMilliseconds &&
        positionMilliseconds <= endMs;
  }

  TextItem copyWith({
    String? id,
    String? text,
    Offset? position,
    TextStyle? style,
    TextAlign? textAlign,
    double? rotation,
    int? startTimeMilliseconds,
    int? endTimeMilliseconds,
  }) {
    return TextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      style: style ?? this.style,
      textAlign: textAlign ?? this.textAlign,
      rotation: rotation ?? this.rotation,
      startTimeMilliseconds:
          startTimeMilliseconds ?? this.startTimeMilliseconds,
      endTimeMilliseconds: endTimeMilliseconds ?? this.endTimeMilliseconds,
    );
  }
}

class DraggableTextWidget extends StatefulWidget {
  final TextItem textItem;
  final Function(TextItem) onUpdate;
  final Function(TextItem) onDelete;
  final Function(TextItem) onEdit;
  final Function(TextItem) onTimeEdit;
  final bool isSelected;
  final Function() onSelect;

  const DraggableTextWidget({
    required this.textItem,
    required this.onUpdate,
    required this.onDelete,
    required this.onEdit,
    required this.onTimeEdit,
    required this.isSelected,
    required this.onSelect,
    super.key,
  });

  @override
  State<DraggableTextWidget> createState() => _DraggableTextWidgetState();
}

class _DraggableTextWidgetState extends State<DraggableTextWidget> {

  bool _isDragging = false;
  bool _isRotating = false;

  late Offset _currentPosition;
  late double _currentRotation;

  Offset? _lastGlobalPanPosition;

  final GlobalKey _textContainerKey = GlobalKey();

  double _startAngle = 0.0;
  double _startRotation = 0.0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.textItem.position;
    _currentRotation = widget.textItem.rotation;
  }

  @override
  void didUpdateWidget(DraggableTextWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging &&
        oldWidget.textItem.position != widget.textItem.position) {
      _currentPosition = widget.textItem.position;
    }
    if (!_isRotating &&
        oldWidget.textItem.rotation != widget.textItem.rotation) {
      _currentRotation = widget.textItem.rotation;
    }
  }

  void _onTextPanStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
    _lastGlobalPanPosition = details.globalPosition;
  }

  void _onTextPanUpdate(DragUpdateDetails details) {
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

  void _onTextPanEnd(DragEndDetails details) {
    if (_isDragging) {
      setState(() {
        _isDragging = false;
      });
      _lastGlobalPanPosition = null;
      widget.onUpdate(widget.textItem.copyWith(position: _currentPosition));
    }
  }

  void _onRotationStart(DragStartDetails details) {
    setState(() {
      _isRotating = true;
    });
    final RenderBox? renderBox =
        _textContainerKey.currentContext?.findRenderObject() as RenderBox?;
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
          _textContainerKey.currentContext?.findRenderObject() as RenderBox?;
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
      widget.onUpdate(widget.textItem.copyWith(rotation: _currentRotation));
    }
  }

  @override
  Widget build(BuildContext context) {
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
                onPanStart: _onTextPanStart,
                onPanUpdate: _onTextPanUpdate,
                onPanEnd: _onTextPanEnd,
                child: Container(
                  key: _textContainerKey,
                  padding: const EdgeInsets.all(8),
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.systemRed,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        )
                      : BoxDecoration(
                          border: Border.all(
                            color: CupertinoColors.activeBlue.withOpacity(0),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                  child: Text(
                    widget.textItem.text,
                    style: widget.textItem.style,
                    textAlign: widget.textItem.textAlign,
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
                  onTap: () => widget.onDelete(widget.textItem),
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.xmark,
                  ),
                ),
              ),

            if (widget.isSelected)
              Positioned(
                bottom: 0,
                left: 0,
                child: GestureDetector(
                  onTap: () => widget.onTimeEdit(widget.textItem),
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.time,
                  ),
                ),
              ),

            if (widget.isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => widget.onEdit(widget.textItem),
                  child: _buildHandle(
                    color: const Color.fromARGB(255, 243, 243, 243),
                    icon: CupertinoIcons.pencil,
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
      child: Icon(icon, size: 16, color: const Color.fromARGB(255, 0, 0, 0)),
    );
  }
}

import 'package:hive/hive.dart';
import 'package:licenta_ubb/models/position.dart';

part 'project_text_item.g.dart';

const int kTextEndTimeUseVideoDuration = -1;

@HiveType(typeId: 5)
class ProjectTextItem {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String text;
  @HiveField(2)
  final Position position;
  @HiveField(3)
  final double rotation;
  @HiveField(4)
  final int colorValue;
  @HiveField(5)
  final double fontSize;
  @HiveField(6)
  final int fontWeight;
  @HiveField(7)
  final String fontFamily;
  @HiveField(8)
  final int textAlign;
  @HiveField(9, defaultValue: 0)
  final int startTimeMilliseconds;
  @HiveField(10, defaultValue: kTextEndTimeUseVideoDuration)
  final int endTimeMilliseconds;

  const ProjectTextItem({
    required this.id,
    required this.text,
    required this.position,
    this.rotation = 0.0,
    required this.colorValue,
    required this.fontSize,
    required this.fontWeight,
    required this.fontFamily,
    required this.textAlign,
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

  ProjectTextItem copyWith({
    String? id,
    String? text,
    Position? position,
    double? rotation,
    int? colorValue,
    double? fontSize,
    int? fontWeight,
    String? fontFamily,
    int? textAlign,
    int? startTimeMilliseconds,
    int? endTimeMilliseconds,
  }) {
    return ProjectTextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      colorValue: colorValue ?? this.colorValue,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      fontFamily: fontFamily ?? this.fontFamily,
      textAlign: textAlign ?? this.textAlign,
      startTimeMilliseconds:
          startTimeMilliseconds ?? this.startTimeMilliseconds,
      endTimeMilliseconds: endTimeMilliseconds ?? this.endTimeMilliseconds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectTextItem &&
        other.id == id &&
        other.text == text &&
        other.position == position &&
        other.rotation == rotation &&
        other.colorValue == colorValue &&
        other.fontSize == fontSize &&
        other.fontWeight == fontWeight &&
        other.fontFamily == fontFamily &&
        other.textAlign == textAlign &&
        other.startTimeMilliseconds == startTimeMilliseconds &&
        other.endTimeMilliseconds == endTimeMilliseconds;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        text.hashCode ^
        position.hashCode ^
        rotation.hashCode ^
        colorValue.hashCode ^
        fontSize.hashCode ^
        fontWeight.hashCode ^
        fontFamily.hashCode ^
        textAlign.hashCode ^
        startTimeMilliseconds.hashCode ^
        endTimeMilliseconds.hashCode;
  }

  @override
  String toString() => 'ProjectTextItem(id: $id, text: $text)';
}

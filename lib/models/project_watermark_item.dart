import 'package:hive/hive.dart';
import 'package:licenta_ubb/models/position.dart';

part 'project_watermark_item.g.dart';

@HiveType(typeId: 6)
class ProjectWatermarkItem {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String imagePath;
  @HiveField(2)
  final Position position;
  @HiveField(3)
  final double rotation;
  @HiveField(4)
  final double scale;
  @HiveField(5)
  final bool isCustom;

  const ProjectWatermarkItem({
    required this.id,
    required this.imagePath,
    required this.position,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.isCustom = false,
  });

  ProjectWatermarkItem copyWith({
    String? id,
    String? imagePath,
    Position? position,
    double? rotation,
    double? scale,
    bool? isCustom,
  }) {
    return ProjectWatermarkItem(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectWatermarkItem &&
        other.id == id &&
        other.imagePath == imagePath &&
        other.position == position &&
        other.rotation == rotation &&
        other.scale == scale &&
        other.isCustom == isCustom;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        imagePath.hashCode ^
        position.hashCode ^
        rotation.hashCode ^
        scale.hashCode ^
        isCustom.hashCode;
  }

  @override
  String toString() => 'ProjectWatermarkItem(id: $id, imagePath: $imagePath)';
}

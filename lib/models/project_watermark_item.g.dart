// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_watermark_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProjectWatermarkItemAdapter extends TypeAdapter<ProjectWatermarkItem> {
  @override
  final int typeId = 6;

  @override
  ProjectWatermarkItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectWatermarkItem(
      id: fields[0] as String,
      imagePath: fields[1] as String,
      position: fields[2] as Position,
      rotation: fields[3] as double,
      scale: fields[4] as double,
      isCustom: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectWatermarkItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.position)
      ..writeByte(3)
      ..write(obj.rotation)
      ..writeByte(4)
      ..write(obj.scale)
      ..writeByte(5)
      ..write(obj.isCustom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectWatermarkItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

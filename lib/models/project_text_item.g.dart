// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_text_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProjectTextItemAdapter extends TypeAdapter<ProjectTextItem> {
  @override
  final int typeId = 5;

  @override
  ProjectTextItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectTextItem(
      id: fields[0] as String,
      text: fields[1] as String,
      position: fields[2] as Position,
      rotation: fields[3] as double,
      colorValue: fields[4] as int,
      fontSize: fields[5] as double,
      fontWeight: fields[6] as int,
      fontFamily: fields[7] as String,
      textAlign: fields[8] as int,
      startTimeMilliseconds: fields[9] == null ? 0 : fields[9] as int,
      endTimeMilliseconds: fields[10] == null ? -1 : fields[10] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectTextItem obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.position)
      ..writeByte(3)
      ..write(obj.rotation)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.fontSize)
      ..writeByte(6)
      ..write(obj.fontWeight)
      ..writeByte(7)
      ..write(obj.fontFamily)
      ..writeByte(8)
      ..write(obj.textAlign)
      ..writeByte(9)
      ..write(obj.startTimeMilliseconds)
      ..writeByte(10)
      ..write(obj.endTimeMilliseconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectTextItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

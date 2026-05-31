// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_sound.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProjectSoundAdapter extends TypeAdapter<ProjectSound> {
  @override
  final int typeId = 7;

  @override
  ProjectSound read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProjectSound(
      filePath: fields[0] as String,
      startTimeMilliseconds: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ProjectSound obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.filePath)
      ..writeByte(1)
      ..write(obj.startTimeMilliseconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectSoundAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

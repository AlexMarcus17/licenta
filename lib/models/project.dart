import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:licenta_ubb/models/project_sound.dart';
import 'package:licenta_ubb/models/project_watermark_item.dart';
import 'package:licenta_ubb/models/project_text_item.dart';

part 'project.g.dart';

@HiveType(typeId: 8)
class Project {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String videoPath;
  @HiveField(3)
  final List<ProjectTextItem> texts;
  @HiveField(4)
  final List<ProjectWatermarkItem> watermarks;
  @HiveField(5)
  final ProjectSound? sound;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime updatedAt;
  @HiveField(8)
  final String? thumbnailPath;
  @HiveField(9)
  final double playbackSpeed;

  Project({
    required this.id,
    required this.name,
    required this.videoPath,
    this.playbackSpeed = 1.0,
    this.texts = const [],
    this.watermarks = const [],
    this.sound,
    required this.createdAt,
    required this.updatedAt,
    this.thumbnailPath,
  });

  Project copyWith({
    String? id,
    String? name,
    String? videoPath,
    List<ProjectTextItem>? texts,
    List<ProjectWatermarkItem>? watermarks,
    ProjectSound? sound,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? thumbnailPath,
    double? playbackSpeed,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      videoPath: videoPath ?? this.videoPath,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      texts: texts ?? this.texts,
      watermarks: watermarks ?? this.watermarks,
      sound: sound ?? this.sound,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
    );
  }

  Project addWatermark(ProjectWatermarkItem watermark) {
    return copyWith(
      watermarks: [...watermarks, watermark],
      updatedAt: DateTime.now(),
    );
  }

  Project removeWatermark(String watermarkId) {
    return copyWith(
      watermarks: watermarks.where((w) => w.id != watermarkId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  Project updateWatermark(ProjectWatermarkItem updatedWatermark) {
    return copyWith(
      watermarks: watermarks
          .map((w) => w.id == updatedWatermark.id ? updatedWatermark : w)
          .toList(),
      updatedAt: DateTime.now(),
    );
  }

  Project addText(ProjectTextItem text) {
    return copyWith(
      texts: [...texts, text],
      updatedAt: DateTime.now(),
    );
  }

  Project removeText(String textId) {
    return copyWith(
      texts: texts.where((t) => t.id != textId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  Project updateText(ProjectTextItem updatedText) {
    return copyWith(
      texts:
          texts.map((t) => t.id == updatedText.id ? updatedText : t).toList(),
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'videoPath': videoPath,
      'playbackSpeed': playbackSpeed,
      'texts': texts.map((t) => t.toString()).toList(),
      'watermarks': watermarks.map((w) => w.toString()).toList(),
      'sound': sound?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      videoPath: json['videoPath'] ?? '',
      playbackSpeed: json['playbackSpeed']?.toDouble() ?? 1.0,
      texts: [],
      watermarks: [],
      sound: json['sound'] != null
          ? ProjectSound.fromJson(json['sound'])
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Project &&
        other.id == id &&
        other.name == name &&
        other.videoPath == videoPath &&
        other.playbackSpeed == playbackSpeed &&
        listEquals(other.texts, texts) &&
        listEquals(other.watermarks, watermarks) &&
        other.sound == sound;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        videoPath.hashCode ^
        playbackSpeed.hashCode ^
        texts.hashCode ^
        watermarks.hashCode ^
        sound.hashCode;
  }

  @override
  String toString() => 'Project(id: $id, name: $name)';
}

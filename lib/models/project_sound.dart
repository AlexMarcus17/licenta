import 'package:hive/hive.dart';

part 'project_sound.g.dart';

@HiveType(typeId: 7)
class ProjectSound {
  @HiveField(0)
  final String filePath;
  @HiveField(1)
  final int startTimeMilliseconds;

  const ProjectSound({
    required this.filePath,
    required this.startTimeMilliseconds,
  });

  ProjectSound copyWith({
    String? filePath,
    int? startTimeMilliseconds,
  }) {
    return ProjectSound(
      filePath: filePath ?? this.filePath,
      startTimeMilliseconds:
          startTimeMilliseconds ?? this.startTimeMilliseconds,
    );
  }

  Duration get startTime => Duration(milliseconds: startTimeMilliseconds);

  Map<String, dynamic> toJson() {
    return {
      'filePath': filePath,
      'startTime': startTimeMilliseconds,
    };
  }

  factory ProjectSound.fromJson(Map<String, dynamic> json) {
    return ProjectSound(
      filePath: json['filePath'] ?? '',
      startTimeMilliseconds: json['startTime'] ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProjectSound &&
        other.filePath == filePath &&
        other.startTimeMilliseconds == startTimeMilliseconds;
  }

  @override
  int get hashCode => filePath.hashCode ^ startTimeMilliseconds.hashCode;

  @override
  String toString() =>
      'ProjectSound(filePath: $filePath, startTime: $startTime)';
}

import 'package:licenta_ubb/models/project.dart';

class ProjectFactory {
  static Project createNewProject({
    required String videoPath,
    String? name,
    String? thumbnailPath,
  }) {
    final now = DateTime.now();
    final id = '${now.millisecondsSinceEpoch}';

    return Project(
      id: id,
      name: name ?? 'Video ${now.day}/${now.month}/${now.year}',
      videoPath: videoPath,
      createdAt: now,
      updatedAt: now,
      thumbnailPath: thumbnailPath,
    );
  }
}

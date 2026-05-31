import 'package:hive_flutter/hive_flutter.dart';
import 'package:licenta_ubb/data/hive_adapters.dart';
import 'package:licenta_ubb/models/models.dart';

class DatabaseHelper {
  static const String _projectBoxName = 'projects';

  static DatabaseHelper? _instance;

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  DatabaseHelper._internal();

  static Future<void> initialize() async {
    await Hive.initFlutter();
    registerHiveAdapters();

    await Hive.openBox<Project>(_projectBoxName);
  }

  Box<Project> get _projectBox => Hive.box<Project>(_projectBoxName);

  Future<void> createProject(Project project) async {
    await _projectBox.put(project.id, project);
  }

  Project? getProject(String id) {
    return _projectBox.get(id);
  }

  List<Project> getAllProjects() {
    return _projectBox.values.toList();
  }

  List<Project> getAllProjectsSorted() {
    final projects = _projectBox.values.toList();
    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return projects;
  }

  Future<void> updateProject(Project project) async {
    final updatedProject = project.copyWith(updatedAt: DateTime.now());
    await _projectBox.put(project.id, updatedProject);
  }

  Future<void> deleteProject(String id) async {
    await _projectBox.delete(id);
  }

  Future<void> deleteAllProjects() async {
    await _projectBox.clear();
  }

  bool projectExists(String id) {
    return _projectBox.containsKey(id);
  }

  int getProjectCount() {
    return _projectBox.length;
  }

  List<Project> searchProjectsByName(String searchTerm) {
    if (searchTerm.isEmpty) return getAllProjectsSorted();

    final projects = _projectBox.values
        .where((project) =>
            project.name.toLowerCase().contains(searchTerm.toLowerCase()))
        .toList();

    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return projects;
  }

  List<Project> getRecentProjects(int count) {
    final projects = getAllProjectsSorted();
    return projects.take(count).toList();
  }

  List<Map<String, dynamic>> exportProjectsToJson() {
    return _projectBox.values.map((project) => project.toJson()).toList();
  }

  Future<void> importProjectsFromJson(
      List<Map<String, dynamic>> jsonProjects) async {
    for (final jsonProject in jsonProjects) {
      final project = Project.fromJson(jsonProject);
      await createProject(project);
    }
  }

  Future<void> updateProjectPlaybackSpeed(
    String projectId,
    double playbackSpeed,
  ) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.copyWith(
        playbackSpeed: playbackSpeed,
        updatedAt: DateTime.now(),
      );
      await updateProject(updatedProject);
    }
  }

  Future<void> updateProjectSound(String projectId, ProjectSound? sound) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.copyWith(
        sound: sound,
        updatedAt: DateTime.now(),
      );
      await updateProject(updatedProject);
    }
  }

  Future<void> addTextToProject(
      String projectId, ProjectTextItem textItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.addText(textItem);
      await updateProject(updatedProject);
    }
  }

  Future<void> updateTextInProject(
      String projectId, ProjectTextItem textItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.updateText(textItem);
      await updateProject(updatedProject);
    }
  }

  Future<void> removeTextFromProject(String projectId, String textId) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.removeText(textId);
      await updateProject(updatedProject);
    }
  }

  Future<void> addWatermarkToProject(
      String projectId, ProjectWatermarkItem watermarkItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.addWatermark(watermarkItem);
      await updateProject(updatedProject);
    }
  }

  Future<void> updateWatermarkInProject(
      String projectId, ProjectWatermarkItem watermarkItem) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.updateWatermark(watermarkItem);
      await updateProject(updatedProject);
    }
  }

  Future<void> removeWatermarkFromProject(
      String projectId, String watermarkId) async {
    final project = getProject(projectId);
    if (project != null) {
      final updatedProject = project.removeWatermark(watermarkId);
      await updateProject(updatedProject);
    }
  }

  Future<void> close() async {
    await _projectBox.close();
  }

  Stream<BoxEvent> get projectChanges => _projectBox.watch();
}

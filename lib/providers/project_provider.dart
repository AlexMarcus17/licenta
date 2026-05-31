import 'package:flutter/foundation.dart';
import 'package:licenta_ubb/data/database_helper.dart';
import 'package:licenta_ubb/models/models.dart';

class ProjectProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  List<Project> _projects = [];
  bool _isLoading = false;
  String _searchTerm = '';

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String get searchTerm => _searchTerm;
  int get projectCount => _projects.length;

  List<Project> get filteredProjects {
    if (_searchTerm.isEmpty) {
      return _projects;
    }
    return _projects
        .where((project) =>
            project.name.toLowerCase().contains(_searchTerm.toLowerCase()))
        .toList();
  }

  Future<void> initialize() async {
    await loadProjects();
  }

  Future<void> loadProjects() async {
    _setLoading(true);

    try {
      _projects = _databaseHelper.getAllProjectsSorted();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading projects: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createProject(Project project) async {
    try {
      await _databaseHelper.createProject(project);
      await loadProjects();
    } catch (e) {
      debugPrint('Error creating project: $e');
      rethrow;
    }
  }

  Future<void> updateProject(Project project) async {
    try {
      await _databaseHelper.updateProject(project);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project: $e');
      rethrow;
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _databaseHelper.deleteProject(projectId);
      await loadProjects();
    } catch (e) {
      debugPrint('Error deleting project: $e');
      rethrow;
    }
  }

  Project? getProject(String projectId) {
    return _databaseHelper.getProject(projectId);
  }

  void searchProjects(String searchTerm) {
    _searchTerm = searchTerm;
    notifyListeners();
  }

  void clearSearch() {
    _searchTerm = '';
    notifyListeners();
  }

  Future<void> updateProjectPlaybackSpeed(
    String projectId,
    double playbackSpeed,
  ) async {
    try {
      await _databaseHelper.updateProjectPlaybackSpeed(
        projectId,
        playbackSpeed,
      );
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project playback speed: $e');
      rethrow;
    }
  }

  Future<void> updateProjectSound(String projectId, ProjectSound? sound) async {
    try {
      await _databaseHelper.updateProjectSound(projectId, sound);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating project sound: $e');
      rethrow;
    }
  }

  Future<void> addTextToProject(
      String projectId, ProjectTextItem textItem) async {
    try {
      await _databaseHelper.addTextToProject(projectId, textItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error adding text to project: $e');
      rethrow;
    }
  }

  Future<void> updateTextInProject(
      String projectId, ProjectTextItem textItem) async {
    try {
      await _databaseHelper.updateTextInProject(projectId, textItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating text in project: $e');
      rethrow;
    }
  }

  Future<void> removeTextFromProject(String projectId, String textId) async {
    try {
      await _databaseHelper.removeTextFromProject(projectId, textId);
      await loadProjects();
    } catch (e) {
      debugPrint('Error removing text from project: $e');
      rethrow;
    }
  }

  Future<void> addWatermarkToProject(
      String projectId, ProjectWatermarkItem watermarkItem) async {
    try {
      await _databaseHelper.addWatermarkToProject(projectId, watermarkItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error adding watermark to project: $e');
      rethrow;
    }
  }

  Future<void> updateWatermarkInProject(
      String projectId, ProjectWatermarkItem watermarkItem) async {
    try {
      await _databaseHelper.updateWatermarkInProject(projectId, watermarkItem);
      await loadProjects();
    } catch (e) {
      debugPrint('Error updating watermark in project: $e');
      rethrow;
    }
  }

  Future<void> removeWatermarkFromProject(
      String projectId, String watermarkId) async {
    try {
      await _databaseHelper.removeWatermarkFromProject(
        projectId,
        watermarkId,
      );
      await loadProjects();
    } catch (e) {
      debugPrint('Error removing watermark from project: $e');
      rethrow;
    }
  }

  List<Project> getRecentProjects(int count) {
    return _databaseHelper.getRecentProjects(count);
  }

  List<Map<String, dynamic>> exportProjects() {
    return _databaseHelper.exportProjectsToJson();
  }

  Future<void> importProjects(List<Map<String, dynamic>> jsonProjects) async {
    try {
      await _databaseHelper.importProjectsFromJson(jsonProjects);
      await loadProjects();
    } catch (e) {
      debugPrint('Error importing projects: $e');
      rethrow;
    }
  }

  Future<void> deleteAllProjects() async {
    try {
      await _databaseHelper.deleteAllProjects();
      await loadProjects();
    } catch (e) {
      debugPrint('Error deleting all projects: $e');
      rethrow;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void dispose() {
    _databaseHelper.close();
    super.dispose();
  }
}

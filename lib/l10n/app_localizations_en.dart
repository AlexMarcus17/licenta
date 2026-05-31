// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get projects => 'Projects';

  @override
  String get editor => 'Editor';

  @override
  String get trim => 'Trim';

  @override
  String get preview => 'Preview';

  @override
  String get next => 'Next';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get download => 'Download';

  @override
  String get createProject => 'Create Project';

  @override
  String get addNewText => 'Add new text';

  @override
  String get createNewVideo => 'Create new\nvideo';

  @override
  String get noProjectsYet => 'No Projects Yet';

  @override
  String get noProjectsMessage =>
      'Create your first video\nto see it appear here';

  @override
  String get deleteProject => 'Delete Project';

  @override
  String deleteProjectConfirm(String projectName) {
    return 'Are you sure you want to delete \"$projectName\"?';
  }

  @override
  String get videoNeedsToBeAtLeast => 'Video needs to be at least 1 second';

  @override
  String get weAreTrimmingYourVideo => 'We are trimming\nyour video...';

  @override
  String get errorProcessingVideo => 'Error processing video';

  @override
  String get extractingWaveforms => 'Extracting waveforms...';

  @override
  String get importSound => 'Import sound';

  @override
  String get exportFailed => 'Export Failed';

  @override
  String get failedToExportVideo => 'Failed to export video';

  @override
  String get success => 'Success';

  @override
  String get videoSavedToGallery => 'Video saved to gallery!';

  @override
  String get error => 'Error';

  @override
  String get failedToShare => 'Failed to share';

  @override
  String get failedToShareVideo => 'Failed to share video';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get failedToSelectVideoFromGallery =>
      'Failed to select video from gallery';

  @override
  String get failedToCreateProject => 'Failed to create project';

  @override
  String get addWatermark => 'Add watermark';

  @override
  String get speed => 'Speed';

  @override
  String get weAreCreatingYourVideo => 'We are creating\nyour video...';

  @override
  String get failedToImportSound =>
      'Failed to import sound file. Please try again.';

  @override
  String get projectNotFound => 'Project not found';

  @override
  String get deleteSound => 'Delete sound';

  @override
  String get textLabel => 'Text';

  @override
  String get watermarkLabel => 'Watermark';

  @override
  String get soundLabel => 'Sound';

  @override
  String get reportLabel => 'Report';

  @override
  String get createReport => 'Create Report';

  @override
  String get addToReport => 'Add to report';

  @override
  String reportFrameAdded(int count) {
    return 'Frame $count added to report';
  }

  @override
  String get reportFrameCaptureFailed => 'Could not capture frame. Try again.';

  @override
  String get reportNoFrames =>
      'Add at least one frame before creating the report.';

  @override
  String get reportPdfFailed => 'Could not create report. Try again.';

  @override
  String get creatingReport => 'Creating report...';

  @override
  String get pauseSoundToAdjustStartPoint =>
      'Pause sound to adjust the start point';

  @override
  String get deleteSoundConfirm =>
      'Are you sure you want to delete this sound?';

  @override
  String currentStartPoint(String time) {
    return 'Current start point: $time';
  }

  @override
  String get failedToLoadVideo => 'Failed to load video';

  @override
  String get textTimingTitle => 'Text timing';

  @override
  String get textTimingStart => 'Start time (mm:ss)';

  @override
  String get textTimingEnd => 'End time (mm:ss)';
}

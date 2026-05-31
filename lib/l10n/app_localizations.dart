import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @editor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editor;

  /// No description provided for @trim.
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get trim;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @createProject.
  ///
  /// In en, this message translates to:
  /// **'Create Project'**
  String get createProject;

  /// No description provided for @addNewText.
  ///
  /// In en, this message translates to:
  /// **'Add new text'**
  String get addNewText;

  /// No description provided for @createNewVideo.
  ///
  /// In en, this message translates to:
  /// **'Create new\nvideo'**
  String get createNewVideo;

  /// No description provided for @noProjectsYet.
  ///
  /// In en, this message translates to:
  /// **'No Projects Yet'**
  String get noProjectsYet;

  /// No description provided for @noProjectsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first video\nto see it appear here'**
  String get noProjectsMessage;

  /// No description provided for @deleteProject.
  ///
  /// In en, this message translates to:
  /// **'Delete Project'**
  String get deleteProject;

  /// No description provided for @deleteProjectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{projectName}\"?'**
  String deleteProjectConfirm(String projectName);

  /// No description provided for @videoNeedsToBeAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Video needs to be at least 1 second'**
  String get videoNeedsToBeAtLeast;

  /// No description provided for @weAreTrimmingYourVideo.
  ///
  /// In en, this message translates to:
  /// **'We are trimming\nyour video...'**
  String get weAreTrimmingYourVideo;

  /// No description provided for @errorProcessingVideo.
  ///
  /// In en, this message translates to:
  /// **'Error processing video'**
  String get errorProcessingVideo;

  /// No description provided for @extractingWaveforms.
  ///
  /// In en, this message translates to:
  /// **'Extracting waveforms...'**
  String get extractingWaveforms;

  /// No description provided for @importSound.
  ///
  /// In en, this message translates to:
  /// **'Import sound'**
  String get importSound;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get exportFailed;

  /// No description provided for @failedToExportVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to export video'**
  String get failedToExportVideo;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @videoSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Video saved to gallery!'**
  String get videoSavedToGallery;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @failedToShare.
  ///
  /// In en, this message translates to:
  /// **'Failed to share'**
  String get failedToShare;

  /// No description provided for @failedToShareVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to share video'**
  String get failedToShareVideo;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// No description provided for @failedToSelectVideoFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Failed to select video from gallery'**
  String get failedToSelectVideoFromGallery;

  /// No description provided for @failedToCreateProject.
  ///
  /// In en, this message translates to:
  /// **'Failed to create project'**
  String get failedToCreateProject;

  /// No description provided for @addWatermark.
  ///
  /// In en, this message translates to:
  /// **'Add watermark'**
  String get addWatermark;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @weAreCreatingYourVideo.
  ///
  /// In en, this message translates to:
  /// **'We are creating\nyour video...'**
  String get weAreCreatingYourVideo;

  /// No description provided for @failedToImportSound.
  ///
  /// In en, this message translates to:
  /// **'Failed to import sound file. Please try again.'**
  String get failedToImportSound;

  /// No description provided for @projectNotFound.
  ///
  /// In en, this message translates to:
  /// **'Project not found'**
  String get projectNotFound;

  /// No description provided for @deleteSound.
  ///
  /// In en, this message translates to:
  /// **'Delete sound'**
  String get deleteSound;

  /// No description provided for @textLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textLabel;

  /// No description provided for @watermarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Watermark'**
  String get watermarkLabel;

  /// No description provided for @soundLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundLabel;

  /// No description provided for @reportLabel.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportLabel;

  /// No description provided for @createReport.
  ///
  /// In en, this message translates to:
  /// **'Create Report'**
  String get createReport;

  /// No description provided for @addToReport.
  ///
  /// In en, this message translates to:
  /// **'Add to report'**
  String get addToReport;

  /// No description provided for @reportFrameAdded.
  ///
  /// In en, this message translates to:
  /// **'Frame {count} added to report'**
  String reportFrameAdded(int count);

  /// No description provided for @reportFrameCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not capture frame. Try again.'**
  String get reportFrameCaptureFailed;

  /// No description provided for @reportNoFrames.
  ///
  /// In en, this message translates to:
  /// **'Add at least one frame before creating the report.'**
  String get reportNoFrames;

  /// No description provided for @reportPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create report. Try again.'**
  String get reportPdfFailed;

  /// No description provided for @creatingReport.
  ///
  /// In en, this message translates to:
  /// **'Creating report...'**
  String get creatingReport;

  /// No description provided for @pauseSoundToAdjustStartPoint.
  ///
  /// In en, this message translates to:
  /// **'Pause sound to adjust the start point'**
  String get pauseSoundToAdjustStartPoint;

  /// No description provided for @deleteSoundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this sound?'**
  String get deleteSoundConfirm;

  /// No description provided for @currentStartPoint.
  ///
  /// In en, this message translates to:
  /// **'Current start point: {time}'**
  String currentStartPoint(String time);

  /// No description provided for @failedToLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video'**
  String get failedToLoadVideo;

  /// No description provided for @textTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Text timing'**
  String get textTimingTitle;

  /// No description provided for @textTimingStart.
  ///
  /// In en, this message translates to:
  /// **'Start time (mm:ss)'**
  String get textTimingStart;

  /// No description provided for @textTimingEnd.
  ///
  /// In en, this message translates to:
  /// **'End time (mm:ss)'**
  String get textTimingEnd;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

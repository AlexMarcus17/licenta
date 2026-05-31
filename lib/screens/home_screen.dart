// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:licenta_ubb/screens/trim_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _createProject(BuildContext context) async {
    try {
      final XFile? video = await ImagePicker().pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null) {
        await _createProjectFromVideo(video.path, context);
      }
    } catch (e) {
      final l10n = AppLocalizations.of(context)!;
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('permission') ||
          errorString.contains('denied') ||
          errorString.contains('access')) {
        toast(l10n.permissionDenied);
      } else {
        toast(l10n.failedToSelectVideoFromGallery);
      }
    }
  }

  Future<void> _createProjectFromVideo(
      String videoPath, BuildContext context) async {
    try {
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) => TrimScreen(file: File(videoPath)),
        ),
      );
    } catch (e) {
      final l10n = AppLocalizations.of(context)!;
      toast(l10n.failedToCreateProject);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppLocalizations.of(context)!.createNewVideo,
                style: const TextStyle(
                  fontSize: 21,
                  color: CupertinoColors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),
              Image.asset(
                'assets/arrow.png',
                color: CupertinoColors.white,
                width: 80,
                height: 80,
              ),
              const SizedBox(height: 26),
              Container(
                width: 235,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 255, 47, 116),
                      Color.fromARGB(255, 253, 116, 0),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: CupertinoButton(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _createProject(context);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/button.png',
                        width: 22,
                        height: 22,
                        color: CupertinoColors.white,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppLocalizations.of(context)!.createProject,
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

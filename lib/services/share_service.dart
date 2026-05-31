// ignore_for_file: use_build_context_synchronously

import 'package:flutter/widgets.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  static Future<void> shareVideo(
    String videoPath,
    BuildContext buttonContext,
  ) async {
    try {
      final renderObject = buttonContext.findRenderObject();
      final box = renderObject is RenderBox ? renderObject : null;

      if (box != null) {
        final Rect origin = box.localToGlobal(Offset.zero) & box.size;

        await Share.shareXFiles(
          [XFile(videoPath)],
          sharePositionOrigin: origin,
        );
      } else {
        await Share.shareXFiles([XFile(videoPath)]);
      }
    } catch (e) {
      try {
        await Share.shareXFiles([XFile(videoPath)]);
      } catch (_) {}

      final l10n = AppLocalizations.of(buttonContext);
      if (l10n != null) {
        toast(l10n.failedToShareVideo);
      } else {
        toast('Failed to share video');
      }
    }
  }

  static Future<void> sharePdf(
    String pdfPath,
    BuildContext buttonContext,
  ) async {
    try {
      final renderObject = buttonContext.findRenderObject();
      final box = renderObject is RenderBox ? renderObject : null;

      if (box != null) {
        final Rect origin = box.localToGlobal(Offset.zero) & box.size;

        await Share.shareXFiles(
          [XFile(pdfPath, mimeType: 'application/pdf')],
          sharePositionOrigin: origin,
        );
      } else {
        await Share.shareXFiles(
          [XFile(pdfPath, mimeType: 'application/pdf')],
        );
      }
    } catch (e) {
      try {
        await Share.shareXFiles(
          [XFile(pdfPath, mimeType: 'application/pdf')],
        );
      } catch (_) {}

      final l10n = AppLocalizations.of(buttonContext);
      if (l10n != null) {
        toast(l10n.failedToShare);
      } else {
        toast('Failed to share');
      }
    }
  }
}

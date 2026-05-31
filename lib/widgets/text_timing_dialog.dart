import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:licenta_ubb/l10n/app_localizations.dart';
import 'package:licenta_ubb/utils/time_format_utils.dart';

class TextTimingResult {
  final int startTimeMilliseconds;
  final int endTimeMilliseconds;

  const TextTimingResult({
    required this.startTimeMilliseconds,
    required this.endTimeMilliseconds,
  });
}

Future<TextTimingResult?> showTextTimingDialog({
  required BuildContext context,
  required int initialStartMs,
  required int initialEndMs,
  required int videoDurationMs,
}) {
  return showCupertinoDialog<TextTimingResult>(
    context: context,
    builder: (dialogContext) {
      return _TextTimingDialog(
        initialStartMs: initialStartMs,
        initialEndMs: initialEndMs,
        videoDurationMs: videoDurationMs,
      );
    },
  );
}

class _TextTimingDialog extends StatefulWidget {
  final int initialStartMs;
  final int initialEndMs;
  final int videoDurationMs;

  const _TextTimingDialog({
    required this.initialStartMs,
    required this.initialEndMs,
    required this.videoDurationMs,
  });

  @override
  State<_TextTimingDialog> createState() => _TextTimingDialogState();
}

class _TextTimingDialogState extends State<_TextTimingDialog> {
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _startController = TextEditingController(
      text: TimeFormatUtils.formatMilliseconds(widget.initialStartMs),
    );
    _endController = TextEditingController(
      text: TimeFormatUtils.formatMilliseconds(widget.initialEndMs),
    );
    _startController.addListener(_revalidate);
    _endController.addListener(_revalidate);
    _revalidate();
  }

  @override
  void dispose() {
    _startController.removeListener(_revalidate);
    _endController.removeListener(_revalidate);
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  void _revalidate() {
    final valid = TimeFormatUtils.isValidTiming(
      startText: _startController.text,
      endText: _endController.text,
      videoDurationMilliseconds: widget.videoDurationMs,
    );
    if (valid != _isValid) {
      setState(() => _isValid = valid);
    }
  }

  void _onConfirm() {
    final parsed = TimeFormatUtils.parseValidTiming(
      startText: _startController.text,
      endText: _endController.text,
      videoDurationMilliseconds: widget.videoDurationMs,
    );
    if (parsed == null) return;

    Navigator.of(context).pop(
      TextTimingResult(
        startTimeMilliseconds: parsed.startMs,
        endTimeMilliseconds: parsed.endMs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CupertinoAlertDialog(
      title: Text(l10n.textTimingTitle),
      content: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          children: [
            CupertinoTextField(
              controller: _startController,
              placeholder: l10n.textTimingStart,
              keyboardType: TextInputType.number,
              inputFormatters: [_TimeInputFormatter()],
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _endController,
              placeholder: l10n.textTimingEnd,
              keyboardType: TextInputType.number,
              inputFormatters: [_TimeInputFormatter()],
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: _isValid ? _onConfirm : null,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

class _TimeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.replaceAll(RegExp(r'[^0-9:]'), '');
    final colonCount = ':'.allMatches(filtered).length;
    if (colonCount > 1) {
      return oldValue;
    }
    if (filtered.length > 5) {
      return oldValue;
    }
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

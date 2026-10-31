import 'dart:async';

import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:field_app/features/dictation/dictation_controller.dart';
import 'package:flutter/material.dart';

/// What the user accepted from the review step.
final class DictationResult {
  const DictationResult({required this.text, required this.mode});
  final String text;
  final DraftInsertMode mode;
}

/// Shows the dictation sheet and returns what the user CONFIRMED, or null.
Future<DictationResult?> showDictationSheet({
  required BuildContext context,
  required SpeechGateway gateway,
  required String fieldLabel,
  required String existingText,
}) {
  return showModalBottomSheet<DictationResult>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) => DictationSheet(
      gateway: gateway,
      fieldLabel: fieldLabel,
      existingText: existingText,
    ),
  );
}

/// The dictation sheet: listening, then "Use this draft?".
class DictationSheet extends StatefulWidget {
  const DictationSheet({
    required this.gateway,
    required this.fieldLabel,
    required this.existingText,
    super.key,
  });

  final SpeechGateway gateway;
  final String fieldLabel;
  final String existingText;

  @override
  State<DictationSheet> createState() => _DictationSheetState();
}

class _DictationSheetState extends State<DictationSheet> {
  late final DictationController _controller =
      DictationController(gateway: widget.gateway);
  final TextEditingController _draft = TextEditingController();
  DraftInsertMode _mode = DraftInsertMode.append;
  bool _seeded = false;

  bool get _hasExisting => widget.existingText.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller.state.addListener(_seedDraft);
    unawaited(_controller.start());
  }

  void _seedDraft() {
    final DictationState current = _controller.state.value;
    if (current is DictationReview) {
      if (!_seeded) {
        _seeded = true;
        _draft.value = TextEditingValue(
          text: current.draft,
          selection: TextSelection.collapsed(offset: current.draft.length),
        );
      }
    } else {
      _seeded = false;
    }
  }

  @override
  void dispose() {
    _controller.state.removeListener(_seedDraft);
    _controller.dispose();
    _draft.dispose();
    super.dispose();
  }

  void _tryAgain() {
    _controller.reset();
    unawaited(_controller.start());
  }

  Future<void> _cancelAndClose() async {
    await _controller.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  void _useDraft() {
    final String text = cleanDraft(_draft.text);
    if (text.isEmpty) return;
    Navigator.of(context).pop(DictationResult(text: text, mode: _mode));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: ValueListenableBuilder<DictationState>(
            valueListenable: _controller.state,
            builder: (BuildContext context, DictationState state, Widget? _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(widget.fieldLabel, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  ..._body(context, state),
                  const SizedBox(height: 12),
                  Text(
                    "Uses your device's speech recognition. Nothing is added "
                    'to the record until you tap Use draft.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, DictationState state) {
    final ThemeData theme = Theme.of(context);
    switch (state) {
      case DictationIdle():
        return const <Widget>[SizedBox(height: 48)];
      case DictationListening(:final String partial):
        return <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.mic, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text('Listening…', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            partial.isEmpty ? 'Speak now.' : partial,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton(
                onPressed: () => unawaited(_cancelAndClose()),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => unawaited(_controller.stop()),
                child: const Text('Stop'),
              ),
            ],
          ),
        ];
      case DictationReview():
        final bool canUse = cleanDraft(_draft.text).isNotEmpty;
        return <Widget>[
          Text('Use this draft?', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Check and edit the text. It is only added if you tap Use draft.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _draft,
            minLines: 2,
            maxLines: 6,
            onChanged: (String _) => setState(() {}),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          if (_hasExisting) ...<Widget>[
            const SizedBox(height: 12),
            SegmentedButton<DraftInsertMode>(
              segments: const <ButtonSegment<DraftInsertMode>>[
                ButtonSegment<DraftInsertMode>(
                  value: DraftInsertMode.append,
                  label: Text('Append'),
                ),
                ButtonSegment<DraftInsertMode>(
                  value: DraftInsertMode.replace,
                  label: Text('Replace'),
                ),
              ],
              selected: <DraftInsertMode>{_mode},
              onSelectionChanged: (Set<DraftInsertMode> value) =>
                  setState(() => _mode = value.first),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Discard'),
              ),
              TextButton(
                onPressed: _tryAgain,
                child: const Text('Try again'),
              ),
              FilledButton(
                onPressed: canUse ? _useDraft : null,
                child: const Text('Use draft'),
              ),
            ],
          ),
        ];
      case DictationFailed(:final SpeechFailureKind kind):
        return <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.error_outline, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dictationFailureMessage(kind),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
              FilledButton(
                onPressed: _tryAgain,
                child: const Text('Try again'),
              ),
            ],
          ),
        ];
    }
  }
}

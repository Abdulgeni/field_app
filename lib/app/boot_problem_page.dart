import 'package:field_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Why the app could not open its database at startup.
enum BootProblem { keyLost, unreadable, encryptionUnavailable, unexpected }

/// A minimal app shown instead of the real one when startup fails.
class BootProblemApp extends StatelessWidget {
  const BootProblemApp({required this.problem, this.onReset, super.key});
  final BootProblem problem;
  final Future<void> Function()? onReset;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Field App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: BootProblemPage(problem: problem, onReset: onReset),
    );
  }
}

/// Explains a startup [BootProblem] and, where it helps, offers a
/// confirmed destructive reset.
class BootProblemPage extends StatefulWidget {
  const BootProblemPage({required this.problem, this.onReset, super.key});
  final BootProblem problem;
  final Future<void> Function()? onReset;

  @override
  State<BootProblemPage> createState() => _BootProblemPageState();
}

class _BootProblemPageState extends State<BootProblemPage> {
  bool _busy = false;

  ({String title, String body}) get _text {
    switch (widget.problem) {
      case BootProblem.keyLost:
        return (
          title: 'Your secure key is missing',
          body:
              'The data on this device is encrypted, and the key that '
              'unlocks it is no longer available. Anything that was not '
              'yet synced cannot be recovered.',
        );
      case BootProblem.unreadable:
        return (
          title: "Your data can't be opened",
          body:
              'The data on this device could not be unlocked or read. '
              'Anything that was not yet synced may not be recoverable.',
        );
      case BootProblem.encryptionUnavailable:
        return (
          title: 'Secure storage is unavailable',
          body:
              'This build cannot encrypt data, so it will not store any. '
              'Please reinstall the app or contact support.',
        );
      case BootProblem.unexpected:
        return (
          title: 'Something went wrong while starting',
          body:
              'Please close the app and open it again. If this keeps '
              'happening, contact support.',
        );
    }
  }

  Future<void> _confirmAndReset() async {
    final Future<void> Function()? reset = widget.onReset;
    if (reset == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Erase all data on this device?'),
        content: const Text(
          'Unsynced changes will be lost permanently. This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Erase'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await reset();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ({String title, String body}) text = _text;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      text.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(text.body, style: theme.textTheme.bodyLarge),
                  if (widget.onReset != null) ...<Widget>[
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _confirmAndReset,
                      child: const Text('Erase and start fresh'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

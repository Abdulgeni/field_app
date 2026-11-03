import 'package:field_app/core/ui/motion.dart';
import 'package:flutter/material.dart';

/// Placeholder rows shown while a list loads.
///
/// The rows pulse gently; with the system "reduce motion" setting they
/// stay still and no animation runs.
class SkeletonList extends StatefulWidget {
  /// Creates a skeleton with [count] rows.
  const SkeletonList({this.count = 5, super.key});

  /// Number of placeholder rows.
  final int count;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.5,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color bar = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: 'Loading',
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _opacity,
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.count,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _Bar(color: bar, width: 180, height: 14),
                        const SizedBox(height: 8),
                        _Bar(color: bar, width: 110, height: 10),
                      ],
                    ),
                  ),
                  _Bar(color: bar, width: 24, height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.width, required this.height});

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

/// A calm empty state: icon badge, title, explanation and optional action.
///
/// Scrolls when content does not fit (large text on a small screen), so
/// it can never overflow. The icon is decorative; the title is a header.
class EmptyState extends StatelessWidget {
  /// Creates an empty state.
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  /// Leading icon.
  final IconData icon;

  /// Short headline.
  final String title;

  /// One or two sentences of explanation.
  final String message;

  /// Optional call to action.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: scheme.secondaryContainer,
                        child: Icon(
                          icon,
                          size: 36,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (action != null) ...<Widget>[
                      const SizedBox(height: 24),
                      action ?? const SizedBox.shrink(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

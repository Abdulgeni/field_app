import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Whether the user asked the system to reduce or remove animation.
///
/// Every animation in the app checks this: when true, content appears in
/// its final state immediately and no ticker keeps running.
bool reducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// A subtle spring: an under-damped spring that overshoots its target by
/// only a few percent and settles within about half a second.
final class SpringCurve extends Curve {
  /// Creates the curve. [dampingRatio] below 1 overshoots; [settleSeconds]
  /// is how many seconds of spring motion the 0..1 input covers.
  SpringCurve({
    this.dampingRatio = 0.72,
    this.stiffness = 380,
    this.settleSeconds = 0.5,
  }) : _simulation = SpringSimulation(
          SpringDescription.withDampingRatio(
            mass: 1,
            stiffness: stiffness,
            ratio: dampingRatio,
          ),
          0,
          1,
          0,
        );

  /// Spring damping ratio.
  final double dampingRatio;

  /// Spring stiffness.
  final double stiffness;

  /// Seconds of spring motion covered by the curve.
  final double settleSeconds;

  final SpringSimulation _simulation;

  @override
  double transformInternal(double t) => _simulation.x(t * settleSeconds);
}

/// Fades, lifts and scales its child into place with a subtle spring the
/// first time it is shown.
///
/// With reduced motion the child is simply shown. [delay] staggers list
/// items; the animation runs once per widget state, so an existing item
/// does not animate again when the list around it changes (give it a key).
class SpringIn extends StatefulWidget {
  /// Creates the wrapper.
  const SpringIn({required this.child, this.delay = Duration.zero, super.key});

  /// The content.
  final Widget child;

  /// How long to wait before the spring starts.
  final Duration delay;

  static const Duration _spring = Duration(milliseconds: 500);

  @override
  State<SpringIn> createState() => _SpringInState();
}

class _SpringInState extends State<SpringIn>
    with SingleTickerProviderStateMixin {
  late final int _totalMs =
      (widget.delay + SpringIn._spring).inMilliseconds;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / _totalMs,
      1,
      curve: SpringCurve(),
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reducedMotion(context)) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double v = _progress.value;
        return Opacity(
          opacity: math.min(1.0, math.max(0.0, v)),
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 12),
            child: Transform.scale(scale: 0.96 + 0.04 * v, child: child),
          ),
        );
      },
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Fades and slides a grid item in, once.
///
/// [claim] is asked the first time this item is built and returns whether the
/// item was never shown before (the grid owns the set of seen ids). Items that
/// were already seen, or any item under reduced motion, render [child] as is,
/// so scrolling back never replays the animation.
class GridEntryAnimation extends StatefulWidget {
  const GridEntryAnimation({
    required this.claim,
    required this.position,
    required this.child,
    super.key,
  });

  final bool Function() claim;

  /// Position inside the newly added batch, used to stagger the start.
  final int position;
  final Widget child;

  @override
  State<GridEntryAnimation> createState() => _GridEntryAnimationState();
}

class _GridEntryAnimationState extends State<GridEntryAnimation> {
  static const _durationMs = 350;
  static const _staggerMs = 40;
  static const _maxStaggerSteps = 8;

  bool? _animate;

  @override
  Widget build(BuildContext context) {
    // Decided once per item lifetime; the item only stores its own decision.
    _animate ??= widget.claim() && !MediaQuery.disableAnimationsOf(context);
    if (!_animate!) return widget.child;
    final steps = math.min(math.max(widget.position, 0), _maxStaggerSteps);
    final delayMs = steps * _staggerMs;
    final totalMs = delayMs + _durationMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(delayMs / totalMs, 1, curve: Curves.easeOutCubic),
      child: widget.child,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - v)),
          child: child,
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_radius.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';

class StatBar extends StatelessWidget {
  const StatBar({
    required this.label,
    required this.value,
    this.max = 255,
    this.animationIndex = 0,
    super.key,
  });

  final String label;
  final int value;
  final int max;

  /// Position of the bar in its list; later bars start slightly later.
  final int animationIndex;

  static const _fillMs = 600;
  static const _staggerMs = 70;

  @override
  Widget build(BuildContext context) {
    final progress = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final delayMs = animationIndex.clamp(0, 10) * _staggerMs;
    final totalMs = _fillMs + delayMs;
    return Semantics(
      container: true,
      label: '$label, $value out of $max',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              SizedBox(
                width: 110,
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '$value',
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  // Fills from 0 only the first time it is shown; later
                  // rebuilds with the same value do not replay it.
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: reduceMotion
                        ? Duration.zero
                        : Duration(milliseconds: totalMs),
                    curve: Interval(
                      delayMs / totalMs,
                      1,
                      curve: Curves.easeOutCubic,
                    ),
                    builder: (context, v, _) =>
                        LinearProgressIndicator(value: v, minHeight: 8),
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

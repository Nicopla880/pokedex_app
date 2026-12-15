import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_radius.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';

class StatBar extends StatelessWidget {
  const StatBar({
    required this.label,
    required this.value,
    this.max = 255,
    super.key,
  });

  final String label;
  final int value;
  final int max;

  @override
  Widget build(BuildContext context) {
    final progress = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Padding(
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
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
          ),
        ],
      ),
    );
  }
}

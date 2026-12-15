import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/formatters/pokemon_formatters.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Height/weight, abilities and base stats.
class DetailInfo extends StatelessWidget {
  const DetailInfo({required this.detail, super.key});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _Measure(
                label: 'Height',
                value: formatHeight(detail.heightMeters),
              ),
            ),
            Expanded(
              child: _Measure(
                label: 'Weight',
                value: formatWeight(detail.weightKg),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Abilities', style: theme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final a in detail.abilities) Chip(label: Text(a))],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Base stats', style: theme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final (i, s) in detail.stats.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: StatBar(
              label: formatStatLabel(s.name),
              value: s.value,
              animationIndex: i,
            ),
          ),
      ],
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(value, style: theme.titleLarge),
        Text(label, style: theme.bodySmall),
      ],
    );
  }
}

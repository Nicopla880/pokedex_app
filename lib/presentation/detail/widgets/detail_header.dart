import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/formatters/pokemon_formatters.dart';
import 'package:pokedex_app/presentation/theme/app_radius.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class DetailHeader extends StatelessWidget {
  const DetailHeader({required this.detail, required this.tint, super.key});

  final PokemonDetail detail;
  final Color tint;

  /// Key of the subtle header tint, for tests.
  static const tintKey = ValueKey<String>('detail-header-tint');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final name = formatPokemonName(detail.name);
    return DecoratedBox(
      key: tintKey,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Text(
              name,
              style: theme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            Text(formatPokemonNumber(detail.id), style: theme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final type in detail.types) PokemonTypeChip(type: type),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

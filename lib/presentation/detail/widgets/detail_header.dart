import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class DetailHeader extends StatelessWidget {
  const DetailHeader({required this.detail, super.key});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final name = detail.name.isEmpty
        ? detail.name
        : detail.name[0].toUpperCase() + detail.name.substring(1);
    return Column(
      children: [
        Text(name, style: theme.headlineMedium, textAlign: TextAlign.center),
        Text(
          '#${detail.id.toString().padLeft(3, '0')}',
          style: theme.titleMedium,
        ),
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
    );
  }
}

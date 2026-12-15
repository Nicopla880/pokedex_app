import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_colors.dart';
import 'package:pokedex_app/presentation/theme/app_radius.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';

class PokemonTypeChip extends StatelessWidget {
  const PokemonTypeChip({required this.type, super.key});

  final String type;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.typeColor(type);
    final textColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          _capitalize(type),
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

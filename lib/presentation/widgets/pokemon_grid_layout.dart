import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/responsive/breakpoints.dart';

/// Layout shared by the real Pokédex grid and its loading skeleton.
abstract final class PokemonGridLayout {
  static const double maxContentWidth = 1200;

  // Image area plus fixed chrome (padding and gap) plus two text lines.
  // The app ignores the OS text scale (see FixedTextScale), so this is fixed.
  static const double cardExtent = 150 + 24 + 48;

  static double paddingFor(ScreenSize size) =>
      size == ScreenSize.mobile ? AppSpacing.md : AppSpacing.lg;

  static SliverGridDelegate delegate({
    required int columns,
    required double padding,
  }) => SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    mainAxisSpacing: padding,
    crossAxisSpacing: padding,
    mainAxisExtent: cardExtent,
  );
}

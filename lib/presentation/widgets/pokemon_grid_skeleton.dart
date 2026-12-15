import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/app_skeleton.dart';
import 'package:pokedex_app/presentation/widgets/pokemon_grid_layout.dart';
import 'package:pokedex_app/presentation/widgets/responsive/breakpoints.dart';

/// Loading placeholder with the same columns, extents and padding as the grid.
class PokemonGridSkeleton extends StatelessWidget {
  const PokemonGridSkeleton({this.itemCount = 12, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading Pokémon',
      liveRegion: true,
      child: ExcludeSemantics(
        child: ResponsiveBuilder(
          builder: (context, size) {
            final padding = PokemonGridLayout.paddingFor(size);
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PokemonGridLayout.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => AppSkeleton(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.all(padding),
                      gridDelegate: PokemonGridLayout.delegate(
                        columns: gridColumnsFor(constraints.maxWidth),
                        padding: padding,
                      ),
                      itemCount: itemCount,
                      itemBuilder: (_, _) => const AppSkeletonBox(),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

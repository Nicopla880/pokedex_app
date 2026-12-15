import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Renders the [SearchCubit] state: skeleton, results grid, empty or error.
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({required this.onTap, super.key});

  final ValueChanged<Pokemon> onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        switch (state.status) {
          case SearchStatus.loading:
          case SearchStatus.idle:
            // Idle with a non-empty query means a debounce is pending: keep
            // the previous results rather than flashing the main list.
            if (state.results.isEmpty) return const PokemonGridSkeleton();
            return _ResultsGrid(results: state.results, onTap: onTap);
          case SearchStatus.failure:
            return AppErrorView(
              message: state.errorMessage ?? 'Something went wrong',
              onRetry: context.read<SearchCubit>().retry,
            );
          case SearchStatus.success:
            if (state.results.isEmpty) {
              return AppEmptyView(
                message: 'No Pokémon match "${state.query.trim()}"',
              );
            }
            return _ResultsGrid(results: state.results, onTap: onTap);
        }
      },
    );
  }
}

class _ResultsGrid extends StatelessWidget {
  const _ResultsGrid({required this.results, required this.onTap});

  final List<Pokemon> results;
  final ValueChanged<Pokemon> onTap;

  @override
  Widget build(BuildContext context) {
    final count = results.length;
    return Stack(
      children: [
        ResponsiveBuilder(
          builder: (context, size) {
            final padding = PokemonGridLayout.paddingFor(size);
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PokemonGridLayout.maxContentWidth,
                ),
                child: ScrollFade(
                  child: LayoutBuilder(
                    builder: (context, constraints) => GridView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.all(padding),
                      gridDelegate: PokemonGridLayout.delegate(
                        columns: gridColumnsFor(constraints.maxWidth),
                        padding: padding,
                      ),
                      itemCount: count,
                      itemBuilder: (context, index) {
                        final pokemon = results[index];
                        return PokemonCard(
                          key: ValueKey('search-result-${pokemon.id}'),
                          pokemon: pokemon,
                          onTap: () => onTap(pokemon),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        Semantics(
          container: true,
          liveRegion: true,
          label: count == 1 ? '1 result' : '$count results',
          child: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

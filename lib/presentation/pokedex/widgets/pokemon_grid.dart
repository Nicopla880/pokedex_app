import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pagination_footer.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Grilla con scroll infinito y pull-to-refresh. Solo maneja el
/// ScrollController; la lógica de paginación vive en el cubit.
class PokemonGrid extends StatefulWidget {
  const PokemonGrid({
    required this.state,
    required this.onLoadMore,
    required this.onRefresh,
    required this.onRetry,
    required this.onTap,
    super.key,
  });

  final PokedexState state;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final ValueChanged<Pokemon> onTap;

  @override
  State<PokemonGrid> createState() => _PokemonGridState();
}

class _PokemonGridState extends State<PokemonGrid> {
  static const _threshold = 300.0;
  static const _maxContentWidth = 1200.0;

  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final pos = _controller.position;
    if (pos.pixels >= pos.maxScrollExtent - _threshold) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, size) {
        final isMobile = size == ScreenSize.mobile;
        final padding = isMobile ? AppSpacing.md : AppSpacing.lg;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = gridColumnsFor(constraints.maxWidth);
                  return CustomScrollView(
                    controller: _controller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.all(padding),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: padding,
                                crossAxisSpacing: padding,
                                childAspectRatio: isMobile ? 0.9 : 1,
                              ),
                          itemCount: widget.state.items.length,
                          itemBuilder: (context, index) {
                            final pokemon = widget.state.items[index];
                            return PokemonCard(
                              pokemon: pokemon,
                              onTap: () => widget.onTap(pokemon),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: PaginationFooter(
                          isLoading:
                              widget.state.status == PokedexStatus.loadingMore,
                          error: widget.state.paginationError,
                          onRetry: widget.onRetry,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/load_more_trigger.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pagination_footer.dart';
import 'package:pokedex_app/presentation/theme/app_spacing.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

/// Grid with infinite scroll and pull-to-refresh. Only manages the
/// ScrollController; pagination logic lives in the cubit.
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
  static const _maxContentWidth = 1200.0;

  // Image area plus fixed chrome (padding and gap) of a card.
  static const _cardImageExtent = 150.0;
  static const _cardChromeExtent = 24.0;
  // Height of the two text lines at the default text scale.
  static const _cardTextExtent = 48.0;

  final _controller = ScrollController();
  final _trigger = const LoadMoreTrigger();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_checkLoadMore);
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(PokemonGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _scheduleCheck();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_checkLoadMore)
      ..dispose();
    super.dispose();
  }

  /// Re-evaluates after layout, e.g. when the content is shorter than the
  /// viewport and no scroll event will ever happen.
  void _scheduleCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkLoadMore();
    });
  }

  void _checkLoadMore() {
    if (!_controller.hasClients) return;
    _trigger.check(
      metrics: _controller.position,
      state: widget.state,
      onLoadMore: widget.onLoadMore,
    );
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    _trigger.check(
      metrics: notification.metrics,
      state: widget.state,
      onLoadMore: widget.onLoadMore,
    );
    return false;
  }

  /// Fixed card height; only the text part grows with the text scale so the
  /// card never overflows with large accessibility fonts.
  double _cardExtent(BuildContext context) =>
      _cardImageExtent +
      _cardChromeExtent +
      MediaQuery.textScalerOf(context).scale(_cardTextExtent);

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
            child: ScrollFade(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _onMetrics,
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
                                    mainAxisExtent: _cardExtent(context),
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
                                  widget.state.status ==
                                  PokedexStatus.loadingMore,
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
            ),
          ),
        );
      },
    );
  }
}

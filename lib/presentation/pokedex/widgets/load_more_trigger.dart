import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';

/// Decides when the grid should ask for the next page.
///
/// Fires when the viewport is within [threshold] of the end of the content,
/// which also covers content that is too short to scroll at all.
class LoadMoreTrigger {
  const LoadMoreTrigger({this.threshold = 300});

  final double threshold;

  /// Whether the state allows requesting another page.
  bool canLoad(PokedexState state) =>
      state.hasMore &&
      state.status == PokedexStatus.success &&
      state.paginationError == null;

  bool isNearEnd(ScrollMetrics metrics) =>
      metrics.pixels >= metrics.maxScrollExtent - threshold;

  /// Calls [onLoadMore] if [state] allows it and [metrics] is near the end.
  bool check({
    required ScrollMetrics metrics,
    required PokedexState state,
    required VoidCallback onLoadMore,
  }) {
    if (!canLoad(state) || !isNearEnd(metrics)) return false;
    onLoadMore();
    return true;
  }
}

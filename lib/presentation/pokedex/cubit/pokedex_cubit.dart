import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';

class PokedexCubit extends Cubit<PokedexState> {
  PokedexCubit(this._getPokemonPage) : super(const PokedexState());

  final GetPokemonPage _getPokemonPage;
  int _offset = 0;

  bool get _busy =>
      state.status == PokedexStatus.loading ||
      state.status == PokedexStatus.loadingMore;

  Future<void> loadInitial() async {
    if (_busy) return;
    emit(const PokedexState(status: PokedexStatus.loading));
    await _fetchFirstPage();
  }

  /// Recarga desde cero sin mostrar el loader a pantalla completa.
  Future<void> refresh() async {
    if (_busy) return;
    await _fetchFirstPage(keepOnFailure: true);
  }

  /// Reintenta la carga inicial o la paginación fallida.
  Future<void> retry() async {
    if (state.status == PokedexStatus.failure) {
      await loadInitial();
    } else {
      await loadMore();
    }
  }

  Future<void> loadMore() async {
    if (_busy || !state.hasMore || state.status != PokedexStatus.success) {
      return;
    }
    emit(state.copyWith(status: PokedexStatus.loadingMore));
    final result = await _getPokemonPage(
      GetPokemonPageParams(limit: ApiConstants.pageSize, offset: _offset),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PokedexStatus.success,
          paginationError: failure.message,
        ),
      ),
      (page) {
        _offset = page.offset + page.items.length;
        emit(
          state.copyWith(
            status: PokedexStatus.success,
            items: _merge(state.items, page.items),
            hasMore: page.hasMore,
            fromCache: page.fromCache,
            clearErrors: true,
          ),
        );
      },
    );
  }

  Future<void> _fetchFirstPage({bool keepOnFailure = false}) async {
    final result = await _getPokemonPage(
      const GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 0),
    );
    result.fold(
      (failure) {
        if (keepOnFailure && state.items.isNotEmpty) {
          emit(state.copyWith(paginationError: failure.message));
        } else {
          emit(
            PokedexState(
              status: PokedexStatus.failure,
              errorMessage: failure.message,
            ),
          );
        }
      },
      (page) {
        _offset = page.offset + page.items.length;
        emit(
          PokedexState(
            status: PokedexStatus.success,
            items: _merge(const [], page.items),
            hasMore: page.hasMore,
            fromCache: page.fromCache,
          ),
        );
      },
    );
  }

  List<Pokemon> _merge(List<Pokemon> current, List<Pokemon> incoming) {
    final ids = current.map((p) => p.id).toSet();
    return [
      ...current,
      for (final p in incoming)
        if (ids.add(p.id)) p,
    ];
  }
}

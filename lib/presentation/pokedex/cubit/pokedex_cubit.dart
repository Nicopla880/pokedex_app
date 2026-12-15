import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';

enum _Request { initial, refresh, more }

class PokedexCubit extends Cubit<PokedexState> {
  PokedexCubit(this._getPokemonPage) : super(const PokedexState());

  final UseCase<PokemonPage, GetPokemonPageParams> _getPokemonPage;
  int _offset = 0;

  /// Monotonically increasing id; only the latest request may emit.
  int _requestId = 0;
  _Request? _inFlight;

  /// Whether the last pagination error came from a failed refresh.
  bool _failedRefresh = false;

  bool _isStale(int id) => isClosed || id != _requestId;

  Future<void> loadInitial() async {
    if (_inFlight == _Request.initial || _inFlight == _Request.refresh) {
      return;
    }
    final id = _begin(_Request.initial);
    _failedRefresh = false;
    emit(const PokedexState(status: PokedexStatus.loading));
    await _fetchFirstPage(id, keepOnFailure: false);
  }

  /// Reloads from scratch without showing the full-screen loader.
  ///
  /// Supersedes an in-flight [loadMore]; ignored while another initial load
  /// or refresh is running.
  Future<void> refresh() async {
    if (_inFlight == _Request.initial || _inFlight == _Request.refresh) {
      return;
    }
    final id = _begin(_Request.refresh);
    await _fetchFirstPage(id, keepOnFailure: true);
  }

  /// Retries the initial load, the failed refresh or the failed pagination.
  Future<void> retry() async {
    if (state.status == PokedexStatus.failure) {
      await loadInitial();
    } else if (_failedRefresh) {
      await refresh();
    } else {
      await _loadMore(isRetry: true);
    }
  }

  /// Ignored while a request is in flight or after a pagination error
  /// (only [retry] clears the error).
  Future<void> loadMore() => _loadMore(isRetry: false);

  int _begin(_Request kind) {
    _inFlight = kind;
    return ++_requestId;
  }

  Future<void> _loadMore({required bool isRetry}) async {
    if (_inFlight != null ||
        !state.hasMore ||
        state.status != PokedexStatus.success ||
        (!isRetry && state.paginationError != null)) {
      return;
    }
    final id = _begin(_Request.more);
    emit(state.copyWith(status: PokedexStatus.loadingMore, clearErrors: true));
    final result = await _getPokemonPage(
      GetPokemonPageParams(limit: ApiConstants.pageSize, offset: _offset),
    );
    if (_isStale(id)) return;
    _inFlight = null;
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
            fromCache: state.fromCache || page.fromCache,
            clearErrors: true,
          ),
        );
      },
    );
  }

  Future<void> _fetchFirstPage(int id, {required bool keepOnFailure}) async {
    final result = await _getPokemonPage(
      const GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 0),
    );
    if (_isStale(id)) return;
    _inFlight = null;
    result.fold(
      (failure) {
        if (keepOnFailure && state.items.isNotEmpty) {
          _failedRefresh = true;
          emit(
            state.copyWith(
              status: PokedexStatus.success,
              paginationError: failure.message,
            ),
          );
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
        _failedRefresh = false;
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

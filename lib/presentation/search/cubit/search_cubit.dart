import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/search/pokemon_search_matcher.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._searchPokemon, {
    this.debounce = const Duration(milliseconds: 300),
  }) : super(const SearchState());

  final UseCase<List<Pokemon>, String> _searchPokemon;
  final Duration debounce;

  Timer? _timer;

  /// Monotonically increasing id; only the latest request may emit.
  int _requestId = 0;

  bool _isStale(int id) => isClosed || id != _requestId;

  /// Debounced search. A blank query goes back to idle immediately and
  /// cancels any pending or in-flight work.
  void onQueryChanged(String query) {
    _timer?.cancel();
    final id = ++_requestId;
    if (PokemonSearchMatcher.normalize(query).isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(
      SearchState(
        status: state.status,
        query: query,
        results: state.results,
        errorMessage: state.errorMessage,
      ),
    );
    _timer = Timer(debounce, () => unawaited(_search(id, query)));
  }

  /// Re-runs the last query immediately (no debounce).
  Future<void> retry() async {
    final query = state.query;
    if (PokemonSearchMatcher.normalize(query).isEmpty) return;
    _timer?.cancel();
    await _search(++_requestId, query);
  }

  /// Resets to idle, cancelling pending and in-flight work.
  void clear() {
    _timer?.cancel();
    _requestId++;
    emit(const SearchState());
  }

  Future<void> _search(int id, String query) async {
    if (_isStale(id)) return;
    emit(
      SearchState(
        status: SearchStatus.loading,
        query: query,
        results: state.results,
      ),
    );
    final result = await _searchPokemon(query);
    if (_isStale(id)) return;
    emit(
      result.fold(
        (failure) => SearchState(
          status: SearchStatus.failure,
          query: query,
          errorMessage: failure.message,
        ),
        (items) => SearchState(
          status: SearchStatus.success,
          query: query,
          results: items,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

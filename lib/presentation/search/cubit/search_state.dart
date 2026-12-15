import 'package:equatable/equatable.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';

enum SearchStatus { idle, loading, success, failure }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.errorMessage,
  });

  final SearchStatus status;

  /// The raw query as last typed.
  final String query;

  /// Matches for the last successful search. May be empty (a success with
  /// no matches). While [status] is loading it keeps the previous results.
  final List<Pokemon> results;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, query, results, errorMessage];
}

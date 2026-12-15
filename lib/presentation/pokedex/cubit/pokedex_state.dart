import 'package:equatable/equatable.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';

enum PokedexStatus { initial, loading, success, failure, loadingMore }

class PokedexState extends Equatable {
  const PokedexState({
    this.status = PokedexStatus.initial,
    this.items = const [],
    this.hasMore = true,
    this.fromCache = false,
    this.errorMessage,
    this.paginationError,
  });

  final PokedexStatus status;
  final List<Pokemon> items;
  final bool hasMore;
  final bool fromCache;

  /// Error from the initial load (status == failure).
  final String? errorMessage;

  /// Pagination error; the list is preserved.
  final String? paginationError;

  bool get isEmpty => status == PokedexStatus.success && items.isEmpty;

  PokedexState copyWith({
    PokedexStatus? status,
    List<Pokemon>? items,
    bool? hasMore,
    bool? fromCache,
    String? errorMessage,
    String? paginationError,
    bool clearErrors = false,
  }) {
    return PokedexState(
      status: status ?? this.status,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
      paginationError: clearErrors
          ? null
          : (paginationError ?? this.paginationError),
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    hasMore,
    fromCache,
    errorMessage,
    paginationError,
  ];
}

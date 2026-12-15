import 'package:equatable/equatable.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';

/// Page of list results.
class PokemonPage extends Equatable {
  const PokemonPage({
    required this.items,
    required this.total,
    required this.offset,
    required this.hasMore,
    this.fromCache = false,
  });

  final List<Pokemon> items;
  final int total;
  final int offset;
  final bool hasMore;

  /// true if the data comes from the local cache (offline mode).
  final bool fromCache;

  @override
  List<Object?> get props => [items, total, offset, hasMore, fromCache];
}

import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';

abstract interface class PokemonRepository {
  /// Strategy: network-first, falling back to cache if the network fails.
  Future<Result<PokemonPage>> getPokemonPage({
    required int limit,
    required int offset,
  });

  /// Strategy: network-first, falling back to cache if the network fails.
  Future<Result<PokemonDetail>> getPokemonDetail(int id);

  /// The lightweight index of every Pokémon (id, name, sprite), used for
  /// local search. Strategy: network-first with cache fallback, memoized in
  /// memory after the first success (the index is effectively static during
  /// a session).
  Future<Result<List<Pokemon>>> getPokemonIndex();
}

import 'package:pokedex_app/core/usecase/usecase.dart';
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
}

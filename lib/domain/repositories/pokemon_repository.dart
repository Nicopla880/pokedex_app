import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';

abstract interface class PokemonRepository {
  /// Estrategia: network-first, con fallback a caché si falla la red.
  Future<Result<PokemonPage>> getPokemonPage({
    required int limit,
    required int offset,
  });

  /// Estrategia: network-first, con fallback a caché si falla la red.
  Future<Result<PokemonDetail>> getPokemonDetail(int id);
}

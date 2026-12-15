import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/domain/search/pokemon_search_matcher.dart';

/// Searches Pokémon by name or number: loads the full index from the
/// repository (failures pass through) and filters it locally.
class SearchPokemon implements UseCase<List<Pokemon>, String> {
  const SearchPokemon(this._repository);

  final PokemonRepository _repository;

  @override
  Future<Result<List<Pokemon>>> call(String query) async {
    final result = await _repository.getPokemonIndex();
    return result.map((index) => PokemonSearchMatcher.search(index, query));
  }
}

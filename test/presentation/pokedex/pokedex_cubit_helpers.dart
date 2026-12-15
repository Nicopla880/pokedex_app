import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';

class MockGetPokemonPage extends Mock
    implements UseCase<PokemonPage, GetPokemonPageParams>;

const firstPageParams = GetPokemonPageParams(
  limit: ApiConstants.pageSize,
  offset: 0,
);

Pokemon testPokemon(int id) => Pokemon(id: id, name: 'p$id', imageUrl: 'u$id');

PokemonPage testPage(
  List<int> ids, {
  int offset = 0,
  bool hasMore = true,
  bool fromCache = false,
}) => PokemonPage(
  items: ids.map(testPokemon).toList(),
  total: 100,
  offset: offset,
  hasMore: hasMore,
  fromCache: fromCache,
);

/// Registers the fallback value needed by `any()` matchers on the use case.
void registerPokedexFallbacks() {
  registerFallbackValue(const GetPokemonPageParams(limit: 1, offset: 0));
}

/// Makes [useCase] answer every call with [result].
void stubPage(MockGetPokemonPage useCase, Result<PokemonPage> result) =>
    when(() => useCase(any())).thenAnswer((_) async => result);

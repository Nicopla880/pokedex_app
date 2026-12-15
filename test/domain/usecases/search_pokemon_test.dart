import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/domain/usecases/search_pokemon.dart';

class _MockRepository extends Mock implements PokemonRepository;

void main() {
  late _MockRepository repository;
  late SearchPokemon useCase;
  const pikachu = Pokemon(id: 25, name: 'pikachu', imageUrl: 'img');
  const bulbasaur = Pokemon(id: 1, name: 'bulbasaur', imageUrl: 'img');

  setUp(() {
    repository = _MockRepository();
    useCase = SearchPokemon(repository);
  });

  test('filters the repository index with the matcher', () async {
    when(() => repository.getPokemonIndex())
        .thenAnswer((_) async => right([bulbasaur, pikachu]));

    expect((await useCase('pika')).getOrElse((_) => []), [pikachu]);
    expect((await useCase('#1')).getOrElse((_) => []), [bulbasaur]);
    expect((await useCase('')).getOrElse((_) => [pikachu]), isEmpty);
  });

  test('passes failures through', () async {
    when(() => repository.getPokemonIndex())
        .thenAnswer((_) async => left(const NetworkFailure()));

    expect(
      await useCase('pika'),
      left<Failure, List<Pokemon>>(const NetworkFailure()),
    );
  });
}

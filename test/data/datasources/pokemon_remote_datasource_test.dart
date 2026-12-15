import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/network/api_client.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';

import '../../fixtures/pokemon_fixtures.dart';

class _MockClient extends Mock implements ApiClient;

void main() {
  late _MockClient client;
  late PokemonRemoteDataSourceImpl dataSource;

  setUp(() {
    client = _MockClient();
    dataSource = PokemonRemoteDataSourceImpl(client);
  });

  test(
    'getPokemonIndex requests everything and parses ids from urls',
    () async {
      when(
        () => client.get(
          '/pokemon',
          queryParameters: {'limit': 100000, 'offset': 0},
        ),
      ).thenAnswer((_) async => indexJson);

      final index = await dataSource.getPokemonIndex();

      expect(index.results.map((e) => e.id), [1, 25, 26]);
      expect(index.results.map((e) => e.name), [
        'bulbasaur',
        'pikachu',
        'raichu',
      ]);
    },
  );

  test('getPokemonIndex maps a malformed payload to ServerException', () {
    when(
      () => client.get(any(), queryParameters: any(named: 'queryParameters')),
    ).thenAnswer((_) async => {'results': 'oops'});

    expect(dataSource.getPokemonIndex(), throwsA(isA<ServerException>()));
  });
}

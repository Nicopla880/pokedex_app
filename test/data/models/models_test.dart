import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';

import '../../fixtures/pokemon_fixtures.dart';

void main() {
  group('PokemonModel', () {
    test('extracts the id from the url and builds the sprite', () {
      final model = PokemonModel.fromJson(
        (pageJson['results'] as List<dynamic>).first as Map<String, dynamic>,
      );
      expect(model.id, 1);
      expect(model.toEntity().imageUrl, ApiConstants.spriteUrl(1));
    });

    test('idFromUrl supports url without trailing slash', () {
      expect(PokemonModel.idFromUrl('https://x.co/api/v2/pokemon/25'), 25);
    });
  });

  group('PokemonPageModel', () {
    final model = PokemonPageModel.fromJson(pageJson);

    test('parses count, next and results', () {
      expect(model.count, 1302);
      expect(model.results.map((e) => e.name), ['bulbasaur', 'ivysaur']);
    });

    test('hasMore is true if items remain', () {
      final page = model.toEntity(offset: 0);
      expect(page.hasMore, isTrue);
      expect(page.items, hasLength(2));
      expect(page.fromCache, isFalse);
    });

    test('hasMore is false when next is null', () {
      final last = PokemonPageModel(count: 1302, results: model.results);
      expect(last.toEntity(offset: 1300).hasMore, isFalse);
    });

    test('hasMore is false on an empty page even if next is set', () {
      const empty = PokemonPageModel(
        count: 1302,
        next: 'https://x.co/next',
        results: [],
      );
      expect(empty.toEntity(offset: 0).hasMore, isFalse);
    });

    test('toJson/fromJson round-trips', () {
      final again = PokemonPageModel.fromJson(model.toJson());
      expect(again.toEntity(offset: 0), model.toEntity(offset: 0));
    });
  });

  group('PokemonDetailModel', () {
    final model = PokemonDetailModel.fromJson(detailJson);

    test('parses the detail fields', () {
      final entity = model.toEntity();
      expect(entity.id, 25);
      expect(entity.types, ['electric']);
      expect(entity.abilities, ['static', 'lightning-rod']);
      expect(entity.stats.first, const PokemonStat(name: 'hp', value: 35));
      expect(entity.imageUrl, 'https://example.com/artwork/25.png');
      expect(entity.heightMeters, 0.4);
      expect(entity.weightKg, 6);
    });

    test('uses the default sprite if there is no official-artwork', () {
      final json = Map<String, dynamic>.of(detailJson)
        ..['sprites'] = {'front_default': 'x', 'other': <String, dynamic>{}};
      expect(
        PokemonDetailModel.fromJson(json).imageUrl,
        ApiConstants.spriteUrl(25),
      );
    });

    test('toJson/fromJson round-trips', () {
      final again = PokemonDetailModel.fromJson(model.toJson());
      expect(again.toEntity(), model.toEntity());
    });

    test('fromCache propagates to the entity', () {
      expect(model.toEntity(fromCache: true).fromCache, isTrue);
    });
  });
}

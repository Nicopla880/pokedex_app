import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';

import '../../fixtures/pokemon_fixtures.dart';

void main() {
  late Directory dir;
  late Box<String> box;
  late PokemonLocalDataSourceImpl dataSource;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('hive_test');
    Hive.init(dir.path);
    box = await Hive.openBox<String>('test_box');
    dataSource = PokemonLocalDataSourceImpl(box);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  test('devuelve null si no hay entrada', () async {
    expect(await dataSource.getPage(limit: 20, offset: 0), isNull);
    expect(await dataSource.getDetail(1), isNull);
  });

  test('guarda y lee una página con la clave page_{limit}_{offset}', () async {
    await dataSource.cachePage(
      limit: 20,
      offset: 40,
      page: PokemonPageModel.fromJson(pageJson),
    );
    expect(box.containsKey('page_20_40'), isTrue);
    final entry = jsonDecode(box.get('page_20_40')!) as Map<String, dynamic>;
    expect(entry['schemaVersion'], 1);
    expect(entry['savedAt'], isA<int>());
    final page = await dataSource.getPage(limit: 20, offset: 40);
    expect(page?.count, 1302);
  });

  test('guarda y lee un detalle con la clave detail_{id}', () async {
    await dataSource.cacheDetail(PokemonDetailModel.fromJson(detailJson));
    expect(box.containsKey('detail_25'), isTrue);
    expect((await dataSource.getDetail(25))?.name, 'pikachu');
  });

  test('schemaVersion distinto descarta la entrada', () async {
    await box.put(
      'detail_25',
      jsonEncode({'savedAt': 0, 'schemaVersion': 99, 'data': detailJson}),
    );
    expect(await dataSource.getDetail(25), isNull);
    expect(box.containsKey('detail_25'), isFalse);
  });

  test('JSON corrupto se descarta', () async {
    await box.put('detail_25', '{no es json');
    expect(await dataSource.getDetail(25), isNull);
    expect(box.containsKey('detail_25'), isFalse);
  });
}

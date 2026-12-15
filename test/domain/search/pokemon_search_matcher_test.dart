import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/search/pokemon_search_matcher.dart';

Pokemon _p(int id, String name) =>
    Pokemon(id: id, name: name, imageUrl: 'img/$id');

void main() {
  final index = [
    _p(1, 'bulbasaur'),
    _p(2, 'ivysaur'),
    _p(4, 'charmander'),
    _p(25, 'pikachu'),
    _p(26, 'raichu'),
    _p(250, 'ho-oh'),
    _p(251, 'celebi'),
    _p(2500, 'pika'),
    _p(2501, 'xpika'),
    _p(10025, 'pikachu-cosplay'),
  ];
  List<int> ids(String q, {int? limit}) => PokemonSearchMatcher.search(
    index,
    q,
    limit: limit ?? PokemonSearchMatcher.defaultLimit,
  ).map((e) => e.id).toList();

  test('empty and blank queries return nothing', () {
    expect(ids(''), isEmpty);
    expect(ids('   '), isEmpty);
    expect(ids('#'), isEmpty);
  });

  test('numeric: exact id first, then ids starting with the digits', () {
    expect(ids('25'), [25, 250, 251, 2500, 2501]);
  });

  test('numeric: leading # and zeros are ignored', () {
    expect(ids('#25').first, 25);
    expect(ids(' #025 ').first, 25);
    expect(ids('4'), [4]);
  });

  test('numeric does not match names or inner digits', () {
    expect(ids('5'), isEmpty);
    expect(ids('99999'), isEmpty);
  });

  test('text: case-insensitive, contains', () {
    expect(ids('SAUR'), [1, 2]);
    expect(ids('  Char '), [4]);
  });

  test('text: ranks exact > startsWith > contains, then by id', () {
    // exact: pika(2500); startsWith: pikachu(25), pikachu-cosplay(10025);
    // contains: xpika(2501).
    expect(ids('pika'), [2500, 25, 10025, 2501]);
  });

  test('text with # prefix is normalized', () {
    expect(ids('#raichu'), [26]);
  });

  test('caps the number of results', () {
    final many = [for (var i = 1; i <= 200; i++) _p(i, 'mon$i')];
    expect(PokemonSearchMatcher.search(many, 'mon'), hasLength(60));
    expect(PokemonSearchMatcher.search(many, 'mon', limit: 5), hasLength(5));
    expect(PokemonSearchMatcher.search(many, '1'), hasLength(60));
  });

  test('no match returns an empty list', () {
    expect(ids('zzz'), isEmpty);
  });
}

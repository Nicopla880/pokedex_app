import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/presentation/detail/detail_formatters.dart';

void main() {
  test('formatPokemonName', () {
    expect(formatPokemonName('pikachu'), 'Pikachu');
    expect(formatPokemonName(''), '');
  });

  test('formatPokemonNumber', () {
    expect(formatPokemonNumber(5), '#005');
    expect(formatPokemonNumber(1025), '#1025');
  });

  test('formatStatLabel', () {
    expect(formatStatLabel('hp'), 'HP');
    expect(formatStatLabel('attack'), 'Attack');
    expect(formatStatLabel('special-attack'), 'Special Attack');
    expect(formatStatLabel('special-defense'), 'Special Defense');
  });
}

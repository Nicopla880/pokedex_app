import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';

/// Respuesta de `/pokemon/{id}`. `toJson` conserva la forma de la API para
/// que `fromJson` sirva tanto para red como para caché.
class PokemonDetailModel {
  const PokemonDetailModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.height,
    required this.weight,
    required this.types,
    required this.abilities,
    required this.stats,
  });

  factory PokemonDetailModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    return PokemonDetailModel(
      id: id,
      name: json['name'] as String,
      imageUrl: _artwork(json['sprites']) ?? ApiConstants.spriteUrl(id),
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: _namesOf(json['types'], 'type'),
      abilities: _namesOf(json['abilities'], 'ability'),
      stats: (json['stats'] as List<dynamic>).map((e) {
        final map = e as Map<String, dynamic>;
        final stat = map['stat'] as Map<String, dynamic>;
        return PokemonStatModel(
          name: stat['name'] as String,
          value: map['base_stat'] as int,
        );
      }).toList(),
    );
  }

  final int id;
  final String name;
  final String imageUrl;
  final int height;
  final int weight;
  final List<String> types;
  final List<String> abilities;
  final List<PokemonStatModel> stats;

  static String? _artwork(Object? sprites) {
    if (sprites is! Map<String, dynamic>) return null;
    final other = sprites['other'];
    if (other is! Map<String, dynamic>) return null;
    final artwork = other['official-artwork'];
    if (artwork is! Map<String, dynamic>) return null;
    return artwork['front_default'] as String?;
  }

  static List<String> _namesOf(Object? list, String key) =>
      (list! as List<dynamic>)
          .map(
            (e) =>
                ((e as Map<String, dynamic>)[key]
                        as Map<String, dynamic>)['name']
                    as String,
          )
          .toList();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'height': height,
    'weight': weight,
    'sprites': {
      'other': {
        'official-artwork': {'front_default': imageUrl},
      },
    },
    'types': [
      for (final t in types)
        {
          'type': {'name': t},
        },
    ],
    'abilities': [
      for (final a in abilities)
        {
          'ability': {'name': a},
        },
    ],
    'stats': [
      for (final s in stats)
        {
          'base_stat': s.value,
          'stat': {'name': s.name},
        },
    ],
  };

  PokemonDetail toEntity({bool fromCache = false}) => PokemonDetail(
    id: id,
    name: name,
    imageUrl: imageUrl,
    heightDm: height,
    weightHg: weight,
    types: types,
    abilities: abilities,
    stats: stats.map((s) => PokemonStat(name: s.name, value: s.value)).toList(),
    fromCache: fromCache,
  );
}

class PokemonStatModel {
  const PokemonStatModel({required this.name, required this.value});

  final String name;
  final int value;
}

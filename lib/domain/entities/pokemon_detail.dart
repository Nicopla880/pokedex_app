import 'package:equatable/equatable.dart';

class PokemonStat extends Equatable {
  const PokemonStat({required this.name, required this.value});

  final String name;
  final int value;

  @override
  List<Object?> get props => [name, value];
}

class PokemonDetail extends Equatable {
  const PokemonDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.heightDm,
    required this.weightHg,
    required this.types,
    required this.abilities,
    required this.stats,
    this.fromCache = false,
  });

  final int id;
  final String name;
  final String imageUrl;

  /// Altura en decímetros (tal cual la API).
  final int heightDm;

  /// Peso en hectogramos (tal cual la API).
  final int weightHg;
  final List<String> types;
  final List<String> abilities;
  final List<PokemonStat> stats;
  final bool fromCache;

  double get heightMeters => heightDm / 10;
  double get weightKg => weightHg / 10;

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        heightDm,
        weightHg,
        types,
        abilities,
        stats,
        fromCache,
      ];
}

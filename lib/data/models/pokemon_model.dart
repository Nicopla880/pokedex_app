import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';

/// Ítem del listado: `{name, url}` donde url termina en `/pokemon/{id}/`.
class PokemonModel {
  const PokemonModel({required this.id, required this.name, required this.url});

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    return PokemonModel(
      id: idFromUrl(url),
      name: json['name'] as String,
      url: url,
    );
  }

  final int id;
  final String name;
  final String url;

  static int idFromUrl(String url) {
    final segments = Uri.parse(url).pathSegments.where((s) => s.isNotEmpty);
    return int.parse(segments.last);
  }

  Map<String, dynamic> toJson() => {'name': name, 'url': url};

  Pokemon toEntity() =>
      Pokemon(id: id, name: name, imageUrl: ApiConstants.spriteUrl(id));
}

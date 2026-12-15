import 'package:pokedex_app/data/models/pokemon_model.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';

/// Response of `/pokemon?limit&offset`: `{count, next, results}`.
class PokemonPageModel {
  const PokemonPageModel({
    required this.count,
    required this.results,
    this.next,
  });

  factory PokemonPageModel.fromJson(Map<String, dynamic> json) {
    final results = (json['results'] as List<dynamic>)
        .map((e) => PokemonModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return PokemonPageModel(
      count: json['count'] as int,
      next: json['next'] as String?,
      results: results,
    );
  }

  final int count;
  final String? next;
  final List<PokemonModel> results;

  Map<String, dynamic> toJson() => {
    'count': count,
    'next': next,
    'results': results.map((e) => e.toJson()).toList(),
  };

  PokemonPage toEntity({required int offset, bool fromCache = false}) =>
      PokemonPage(
        items: results.map((e) => e.toEntity()).toList(),
        total: count,
        offset: offset,
        hasMore: next != null && results.isNotEmpty,
        fromCache: fromCache,
      );
}

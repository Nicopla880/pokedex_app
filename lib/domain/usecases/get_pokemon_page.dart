import 'package:equatable/equatable.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';

class GetPokemonPageParams extends Equatable {
  const GetPokemonPageParams({required this.limit, required this.offset});

  final int limit;
  final int offset;

  @override
  List<Object?> get props => [limit, offset];
}

class GetPokemonPage implements UseCase<PokemonPage, GetPokemonPageParams> {
  const GetPokemonPage(this._repository);

  final PokemonRepository _repository;

  @override
  Future<Result<PokemonPage>> call(GetPokemonPageParams params) =>
      _repository.getPokemonPage(limit: params.limit, offset: params.offset);
}

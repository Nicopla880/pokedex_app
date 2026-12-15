import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';

class GetPokemonDetail implements UseCase<PokemonDetail, int> {
  const GetPokemonDetail(this._repository);

  final PokemonRepository _repository;

  @override
  Future<Result<PokemonDetail>> call(int id) =>
      _repository.getPokemonDetail(id);
}

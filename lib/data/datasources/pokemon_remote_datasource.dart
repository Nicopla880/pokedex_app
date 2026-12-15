import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/network/dio_client.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';

abstract interface class PokemonRemoteDataSource {
  Future<PokemonPageModel> getPokemonPage({
    required int limit,
    required int offset,
  });

  Future<PokemonDetailModel> getPokemonDetail(int id);
}

class PokemonRemoteDataSourceImpl implements PokemonRemoteDataSource {
  const PokemonRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<PokemonPageModel> getPokemonPage({
    required int limit,
    required int offset,
  }) async {
    final json = await _client.get(
      '/pokemon',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    return _parse<PokemonPageModel>(() => PokemonPageModel.fromJson(json));
  }

  @override
  Future<PokemonDetailModel> getPokemonDetail(int id) async {
    final json = await _client.get('/pokemon/$id');
    return _parse<PokemonDetailModel>(() => PokemonDetailModel.fromJson(json));
  }

  T _parse<T>(T Function() parser) {
    try {
      return parser();
      // TypeError es la señal de un payload con forma inesperada.
      // ignore: avoid_catching_errors
    } on TypeError catch (e) {
      throw ServerException(message: 'Payload inválido: $e');
    } on FormatException catch (e) {
      throw ServerException(message: 'Payload inválido: $e');
    }
  }
}

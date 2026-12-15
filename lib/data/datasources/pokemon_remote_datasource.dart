import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/network/api_client.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';

abstract interface class PokemonRemoteDataSource {
  Future<PokemonPageModel> getPokemonPage({
    required int limit,
    required int offset,
  });

  Future<PokemonDetailModel> getPokemonDetail(int id);

  /// Every `{name, url}` entry in a single request.
  Future<PokemonPageModel> getPokemonIndex();
}

/// Remote data source. Transport errors arrive already translated to
/// `AppException` by the [ApiClient]; this class additionally maps payload
/// parsing errors to `ServerException`. The repository turns all of them into
/// `Failure`s.
class PokemonRemoteDataSourceImpl implements PokemonRemoteDataSource {
  const PokemonRemoteDataSourceImpl(this._client);

  final ApiClient _client;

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

  @override
  Future<PokemonPageModel> getPokemonIndex() async {
    final json = await _client.get(
      '/pokemon',
      queryParameters: {'limit': ApiConstants.indexLimit, 'offset': 0},
    );
    return _parse<PokemonPageModel>(() => PokemonPageModel.fromJson(json));
  }

  T _parse<T>(T Function() parser) {
    try {
      return parser();
      // A TypeError signals a payload with an unexpected shape.
      // ignore: avoid_catching_errors
    } on TypeError catch (e) {
      throw ServerException(message: 'Invalid payload: $e');
    } on FormatException catch (e) {
      throw ServerException(message: 'Invalid payload: $e');
    }
  }
}

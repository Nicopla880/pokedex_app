import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:pokedex_app/core/network/api_client.dart';
import 'package:pokedex_app/core/network/dio_client.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/domain/usecases/search_pokemon.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';

final GetIt sl = GetIt.instance;

/// Composition root: registers all dependencies. Singletons for
/// infrastructure, repositories and use cases (registered against their
/// abstractions); factories for the Cubits (one per screen).
Future<void> configureDependencies() async {
  await Hive.initFlutter();
  final box = await _openCacheBox();

  sl
    // Core
    ..registerLazySingleton<ApiClient>(DioClient.new)
    // Data
    ..registerLazySingleton<PokemonRemoteDataSource>(
      () => PokemonRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PokemonLocalDataSource>(
      () => PokemonLocalDataSourceImpl(box),
    )
    ..registerLazySingleton<PokemonRepository>(
      () => PokemonRepositoryImpl(sl(), sl()),
    )
    // Domain
    ..registerLazySingleton<UseCase<PokemonPage, GetPokemonPageParams>>(
      () => GetPokemonPage(sl()),
    )
    ..registerLazySingleton<UseCase<PokemonDetail, int>>(
      () => GetPokemonDetail(sl()),
    )
    ..registerLazySingleton<UseCase<List<Pokemon>, String>>(
      () => SearchPokemon(sl()),
    )
    // Presentation
    ..registerFactory(() => PokedexCubit(sl()))
    ..registerFactory(() => DetailCubit(sl()))
    ..registerFactory(() => SearchCubit(sl()));
}

/// Opens the cache box. A corrupted box is only a cache, so on failure it is
/// deleted from disk and opened again empty.
Future<Box<String>> _openCacheBox() async {
  try {
    return await PokemonLocalDataSourceImpl.openBox();
  } on Object {
    await Hive.deleteBoxFromDisk(PokemonLocalDataSourceImpl.boxName);
    return await PokemonLocalDataSourceImpl.openBox();
  }
}

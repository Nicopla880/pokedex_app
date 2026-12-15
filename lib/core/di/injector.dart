import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:pokedex_app/core/network/dio_client.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';

final GetIt sl = GetIt.instance;

/// Registra todas las dependencias. Singletons para infraestructura y
/// repositorios; factories para los Cubits (uno por pantalla).
Future<void> configureDependencies() async {
  await Hive.initFlutter();
  final box = await PokemonLocalDataSourceImpl.openBox();

  sl
    // Core
    ..registerLazySingleton<DioClient>(DioClient.new)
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
    ..registerLazySingleton(() => GetPokemonPage(sl()))
    ..registerLazySingleton(() => GetPokemonDetail(sl()))
    // Presentation
    ..registerFactory(() => PokedexCubit(sl()))
    ..registerFactory(() => DetailCubit(sl()));
}

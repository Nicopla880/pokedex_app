import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository_impl.dart';

import '../../fixtures/pokemon_fixtures.dart';

class _MockRemote extends Mock implements PokemonRemoteDataSource;

class _MockLocal extends Mock implements PokemonLocalDataSource;

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late PokemonRepositoryImpl repo;
  final page = PokemonPageModel.fromJson(pageJson);
  final detail = PokemonDetailModel.fromJson(detailJson);

  setUpAll(() {
    registerFallbackValue(page);
    registerFallbackValue(detail);
  });

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repo = PokemonRepositoryImpl(remote, local);
    when(
      () => local.cachePage(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async {});
    when(() => local.cacheDetail(any())).thenAnswer((_) async {});
  });

  void stubRemotePage(Object error) => when(
    () => remote.getPokemonPage(
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
    ),
  ).thenThrow(error);

  void stubCachedPage(PokemonPageModel? value) => when(
    () => local.getPage(
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
    ),
  ).thenAnswer((_) async => value);

  group('getPokemonPage', () {
    test('online: devuelve remoto y guarda en caché', () async {
      when(() => remote.getPokemonPage(limit: 2, offset: 0))
          .thenAnswer((_) async => page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      final entity = result.getOrElse((_) => throw StateError('left'));
      expect(entity.fromCache, isFalse);
      expect(entity.hasMore, isTrue);
      verify(() => local.cachePage(limit: 2, offset: 0, page: page)).called(1);
    });

    test('un fallo al guardar caché no invalida la respuesta', () async {
      when(() => remote.getPokemonPage(limit: 2, offset: 0))
          .thenAnswer((_) async => page);
      when(
        () => local.cachePage(
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
          page: any(named: 'page'),
        ),
      ).thenThrow(const CacheException());

      expect(
        (await repo.getPokemonPage(limit: 2, offset: 0)).isRight(),
        isTrue,
      );
    });

    test('offline con caché: devuelve caché con fromCache true', () async {
      stubRemotePage(const NetworkException());
      stubCachedPage(page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(
        result.getOrElse((_) => throw StateError('left')).fromCache,
        isTrue,
      );
    });

    test('5xx con caché: usa caché', () async {
      stubRemotePage(const ServerException(statusCode: 503));
      stubCachedPage(page);

      expect(
        (await repo.getPokemonPage(limit: 2, offset: 0)).isRight(),
        isTrue,
      );
    });

    test('offline sin caché: NetworkFailure', () async {
      stubRemotePage(const NetworkException());
      stubCachedPage(null);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const NetworkFailure()));
    });

    test('5xx sin caché: ServerFailure', () async {
      stubRemotePage(const ServerException(statusCode: 500));
      stubCachedPage(null);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const ServerFailure()));
    });

    test('4xx distinto de 404 no cae a caché', () async {
      stubRemotePage(const ServerException(statusCode: 400));
      stubCachedPage(page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const ServerFailure()));
      verifyNever(
        () => local.getPage(
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      );
    });
  });

  group('getPokemonDetail', () {
    test('online: guarda en caché', () async {
      when(() => remote.getPokemonDetail(25)).thenAnswer((_) async => detail);

      final result = await repo.getPokemonDetail(25);

      expect(result.isRight(), isTrue);
      verify(() => local.cacheDetail(detail)).called(1);
    });

    test('offline con caché: fromCache true', () async {
      when(() => remote.getPokemonDetail(25))
          .thenThrow(const NetworkException());
      when(() => local.getDetail(25)).thenAnswer((_) async => detail);

      final result = await repo.getPokemonDetail(25);

      expect(
        result.getOrElse((_) => throw StateError('left')).fromCache,
        isTrue,
      );
    });

    test('offline sin caché: NetworkFailure', () async {
      when(() => remote.getPokemonDetail(25))
          .thenThrow(const NetworkException());
      when(() => local.getDetail(25)).thenAnswer((_) async => null);

      expect(
        await repo.getPokemonDetail(25),
        left<Failure, Object>(const NetworkFailure()),
      );
    });

    test('404: NotFoundFailure sin consultar caché', () async {
      when(() => remote.getPokemonDetail(9999))
          .thenThrow(const NotFoundException());

      expect(
        await repo.getPokemonDetail(9999),
        left<Failure, Object>(const NotFoundFailure()),
      );
      verifyNever(() => local.getDetail(any()));
    });
  });
}

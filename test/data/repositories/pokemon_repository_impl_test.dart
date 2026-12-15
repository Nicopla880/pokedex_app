import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';
import 'package:pokedex_app/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';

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
    registerFallbackValue(PokemonPageModel.fromJson(indexJson));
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
    when(() => local.cacheIndex(any())).thenAnswer((_) async {});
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
    test('online: returns remote and saves to cache', () async {
      when(() => remote.getPokemonPage(limit: 2, offset: 0))
          .thenAnswer((_) async => page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      final entity = result.getOrElse((_) => throw StateError('left'));
      expect(entity.fromCache, isFalse);
      expect(entity.hasMore, isTrue);
      verify(() => local.cachePage(limit: 2, offset: 0, page: page)).called(1);
    });

    test('hasMore is false when the API has no next page', () async {
      const last = PokemonPageModel(count: 2, results: []);
      final lastWithItems = PokemonPageModel(count: 2, results: page.results);
      when(() => remote.getPokemonPage(limit: 2, offset: 0))
          .thenAnswer((_) async => lastWithItems);
      when(() => remote.getPokemonPage(limit: 2, offset: 2))
          .thenAnswer((_) async => last);

      final a = await repo.getPokemonPage(limit: 2, offset: 0);
      final b = await repo.getPokemonPage(limit: 2, offset: 2);

      expect(a.getOrElse((_) => throw StateError('left')).hasMore, isFalse);
      expect(b.getOrElse((_) => throw StateError('left')).hasMore, isFalse);
    });

    test('a cache save failure does not invalidate the response', () async {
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

    test('offline with cache: returns cache with fromCache true', () async {
      stubRemotePage(const NetworkException());
      stubCachedPage(page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(
        result.getOrElse((_) => throw StateError('left')).fromCache,
        isTrue,
      );
    });

    test('5xx with cache: uses cache', () async {
      stubRemotePage(const ServerException(statusCode: 503));
      stubCachedPage(page);

      expect(
        (await repo.getPokemonPage(limit: 2, offset: 0)).isRight(),
        isTrue,
      );
    });

    test('offline without cache: NetworkFailure', () async {
      stubRemotePage(const NetworkException());
      stubCachedPage(null);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const NetworkFailure()));
    });

    test('5xx without cache: ServerFailure', () async {
      stubRemotePage(const ServerException(statusCode: 500));
      stubCachedPage(null);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const ServerFailure()));
    });

    for (final status in [408, 429]) {
      test('$status with cache: falls back to cache', () async {
        stubRemotePage(ServerException(statusCode: status));
        stubCachedPage(page);

        final result = await repo.getPokemonPage(limit: 2, offset: 0);

        expect(
          result.getOrElse((_) => throw StateError('left')).fromCache,
          isTrue,
        );
      });

      test('$status without cache: ServerFailure', () async {
        stubRemotePage(ServerException(statusCode: status));
        stubCachedPage(null);

        final result = await repo.getPokemonPage(limit: 2, offset: 0);

        expect(result, left<Failure, Object>(const ServerFailure()));
      });
    }

    for (final status in [400, 401, 403]) {
      test('$status does not fall back to cache', () async {
        stubRemotePage(ServerException(statusCode: status));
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
    }

    test('404 with a cached entry still returns NotFoundFailure', () async {
      stubRemotePage(const NotFoundException());
      stubCachedPage(page);

      final result = await repo.getPokemonPage(limit: 2, offset: 0);

      expect(result, left<Failure, Object>(const NotFoundFailure()));
      verifyNever(
        () => local.getPage(
          limit: any(named: 'limit'),
          offset: any(named: 'offset'),
        ),
      );
    });
  });

  group('getPokemonDetail', () {
    test('online: saves to cache', () async {
      when(() => remote.getPokemonDetail(25)).thenAnswer((_) async => detail);

      final result = await repo.getPokemonDetail(25);

      expect(result.isRight(), isTrue);
      verify(() => local.cacheDetail(detail)).called(1);
    });

    test('offline with cache: fromCache true', () async {
      when(() => remote.getPokemonDetail(25))
          .thenThrow(const NetworkException());
      when(() => local.getDetail(25)).thenAnswer((_) async => detail);

      final result = await repo.getPokemonDetail(25);

      expect(
        result.getOrElse((_) => throw StateError('left')).fromCache,
        isTrue,
      );
    });

    test('offline without cache: NetworkFailure', () async {
      when(() => remote.getPokemonDetail(25))
          .thenThrow(const NetworkException());
      when(() => local.getDetail(25)).thenAnswer((_) async => null);

      expect(
        await repo.getPokemonDetail(25),
        left<Failure, Object>(const NetworkFailure()),
      );
    });

    test('404: NotFoundFailure without checking cache', () async {
      when(() => remote.getPokemonDetail(9999))
          .thenThrow(const NotFoundException());

      expect(
        await repo.getPokemonDetail(9999),
        left<Failure, Object>(const NotFoundFailure()),
      );
      verifyNever(() => local.getDetail(any()));
    });
  });

  group('getPokemonIndex', () {
    final index = PokemonPageModel.fromJson(indexJson);

    List<int> ids(Result<List<Pokemon>> r) =>
        r.getOrElse((_) => throw StateError('left')).map((e) => e.id).toList();

    test('online: returns entities and caches the index', () async {
      when(() => remote.getPokemonIndex()).thenAnswer((_) async => index);

      final result = await repo.getPokemonIndex();

      expect(ids(result), [1, 25, 26]);
      final first = result.getOrElse((_) => []).first;
      expect(first.imageUrl, ApiConstants.spriteUrl(1));
      verify(() => local.cacheIndex(index)).called(1);
    });

    test('memo: a second call does not hit remote or cache', () async {
      when(() => remote.getPokemonIndex()).thenAnswer((_) async => index);

      await repo.getPokemonIndex();
      final again = await repo.getPokemonIndex();

      expect(ids(again), [1, 25, 26]);
      verify(() => remote.getPokemonIndex()).called(1);
      verifyNever(() => local.getIndex());
    });

    test('concurrent calls share one request', () async {
      when(() => remote.getPokemonIndex()).thenAnswer((_) async => index);

      await Future.wait([repo.getPokemonIndex(), repo.getPokemonIndex()]);

      verify(() => remote.getPokemonIndex()).called(1);
    });

    test('a failure is not memoized', () async {
      when(() => remote.getPokemonIndex()).thenThrow(const NetworkException());
      when(() => local.getIndex()).thenAnswer((_) async => null);
      expect((await repo.getPokemonIndex()).isLeft(), isTrue);

      when(() => remote.getPokemonIndex()).thenAnswer((_) async => index);
      expect(ids(await repo.getPokemonIndex()), [1, 25, 26]);
    });

    test('offline: falls back to the cache', () async {
      when(() => remote.getPokemonIndex()).thenThrow(const NetworkException());
      when(() => local.getIndex()).thenAnswer((_) async => index);

      expect(ids(await repo.getPokemonIndex()), [1, 25, 26]);
    });

    test('transient server errors fall back to the cache', () async {
      for (final status in [null, 408, 429, 500, 503]) {
        final r = PokemonRepositoryImpl(remote, local);
        when(() => remote.getPokemonIndex())
            .thenThrow(ServerException(statusCode: status));
        when(() => local.getIndex()).thenAnswer((_) async => index);

        expect(ids(await r.getPokemonIndex()), [1, 25, 26], reason: '$status');
      }
    });

    test('offline without cache: NetworkFailure', () async {
      when(() => remote.getPokemonIndex()).thenThrow(const NetworkException());
      when(() => local.getIndex()).thenAnswer((_) async => null);

      expect(
        await repo.getPokemonIndex(),
        left<Failure, List<Pokemon>>(const NetworkFailure()),
      );
    });

    test('unreadable cache keeps the original failure', () async {
      when(() => remote.getPokemonIndex()).thenThrow(const NetworkException());
      when(() => local.getIndex()).thenThrow(const CacheException());

      expect(
        await repo.getPokemonIndex(),
        left<Failure, List<Pokemon>>(const NetworkFailure()),
      );
    });

    test('404 and other 4xx do not fall back', () async {
      when(() => local.getIndex()).thenAnswer((_) async => index);

      when(() => remote.getPokemonIndex()).thenThrow(const NotFoundException());
      expect(
        await repo.getPokemonIndex(),
        left<Failure, List<Pokemon>>(const NotFoundFailure()),
      );

      when(() => remote.getPokemonIndex())
          .thenThrow(const ServerException(statusCode: 403));
      expect(
        await repo.getPokemonIndex(),
        left<Failure, List<Pokemon>>(const ServerFailure()),
      );
      verifyNever(() => local.getIndex());
    });

    test('cache write failure does not break a remote success', () async {
      when(() => remote.getPokemonIndex()).thenAnswer((_) async => index);
      when(() => local.cacheIndex(any())).thenThrow(const CacheException());

      expect(ids(await repo.getPokemonIndex()), [1, 25, 26]);
    });
  });
}

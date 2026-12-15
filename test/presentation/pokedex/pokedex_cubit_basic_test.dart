import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';

import 'pokedex_cubit_helpers.dart';

void main() {
  late MockGetPokemonPage useCase;

  setUpAll(registerPokedexFallbacks);

  setUp(() => useCase = MockGetPokemonPage());

  void stub(Result<PokemonPage> r) => stubPage(useCase, r);

  const first = firstPageParams;

  group('PokedexCubit basics and offline', () {
    blocTest<PokedexCubit, PokedexState>(
      'loadInitial succeeds',
      setUp: () => stub(right(testPage([1, 2]))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      expect: () => [
        const PokedexState(status: PokedexStatus.loading),
        PokedexState(
          status: PokedexStatus.success,
          items: [testPokemon(1), testPokemon(2)],
        ),
      ],
      verify: (_) => verify(() => useCase(first)).called(1),
    );

    blocTest<PokedexCubit, PokedexState>(
      'loadInitial with error',
      setUp: () => stub(left(const NetworkFailure())),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      expect: () => [
        const PokedexState(status: PokedexStatus.loading),
        const PokedexState(
          status: PokedexStatus.failure,
          errorMessage: 'No internet connection',
        ),
      ],
    );
    blocTest<PokedexCubit, PokedexState>(
      'empty list is success with empty items',
      setUp: () => stub(right(testPage([], hasMore: false))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      verify: (c) {
        expect(c.state.status, PokedexStatus.success);
        expect(c.state.isEmpty, isTrue);
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'fromCache propagates',
      setUp: () => stub(right(testPage([1], fromCache: true))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      verify: (c) => expect(c.state.fromCache, isTrue),
    );

    blocTest<PokedexCubit, PokedexState>(
      'loadMore concatenates and uses the next offset',
      setUp: () {
        when(() => useCase(first)).thenAnswer(
          (_) async => right<Failure, PokemonPage>(testPage([1, 2])),
        );
        when(
          () => useCase(
            const GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 2),
          ),
        ).thenAnswer(
          (_) async => right<Failure, PokemonPage>(testPage([3, 4], offset: 2)),
        );
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.loadMore();
      },
      verify: (c) {
        expect(c.state.items.map((e) => e.id), [1, 2, 3, 4]);
        expect(c.state.status, PokedexStatus.success);
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'loadMore with hasMore=false does not call the use case',
      setUp: () => stub(right(testPage([1], hasMore: false))),
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.loadMore();
      },
      verify: (_) => verify(() => useCase(any())).called(1),
    );

    blocTest<PokedexCubit, PokedexState>(
      'failed loadMore keeps items and exposes error',
      setUp: () {
        when(() => useCase(first)).thenAnswer(
          (_) async => right<Failure, PokemonPage>(testPage([1, 2])),
        );
        when(
          () => useCase(
            const GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 2),
          ),
        ).thenAnswer((_) async => left(const ServerFailure()));
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.loadMore();
      },
      verify: (c) {
        expect(c.state.status, PokedexStatus.success);
        expect(c.state.items.length, 2);
        expect(c.state.paginationError, 'Server error');
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'retry after initial failure reloads',
      setUp: () {
        var calls = 0;
        when(() => useCase(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? left<Failure, PokemonPage>(const NetworkFailure())
              : right(testPage([1]));
        });
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.retry();
      },
      verify: (c) {
        expect(c.state.status, PokedexStatus.success);
        expect(c.state.items, [testPokemon(1)]);
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'retry after pagination failure retries loadMore',
      setUp: () {
        var calls = 0;
        when(() => useCase(any())).thenAnswer((_) async {
          calls++;
          if (calls == 2) return left(const NetworkFailure());
          return right(
            testPage(calls == 1 ? [1] : [2], offset: calls == 1 ? 0 : 1),
          );
        });
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.loadMore();
        await c.retry();
      },
      verify: (c) {
        expect(c.state.items.map((e) => e.id), [1, 2]);
        expect(c.state.paginationError, isNull);
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'does not duplicate items by id',
      setUp: () {
        var calls = 0;
        when(() => useCase(any())).thenAnswer((_) async {
          calls++;
          return right(
            calls == 1 ? testPage([1, 2]) : testPage([2, 3], offset: 2),
          );
        });
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.loadMore();
      },
      verify: (c) => expect(c.state.items.map((e) => e.id), [1, 2, 3]),
    );

    blocTest<PokedexCubit, PokedexState>(
      'refresh replaces the list without going through loading',
      setUp: () => stub(right(testPage([9]))),
      build: () => PokedexCubit(useCase),
      seed: () => PokedexState(
        status: PokedexStatus.success,
        items: [testPokemon(1), testPokemon(2)],
      ),
      act: (c) => c.refresh(),
      expect: () => [
        PokedexState(status: PokedexStatus.success, items: [testPokemon(9)]),
      ],
    );
  });
}

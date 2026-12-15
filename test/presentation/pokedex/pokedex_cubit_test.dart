import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';

class _MockGetPokemonPage extends Mock implements GetPokemonPage;

Pokemon _p(int id) => Pokemon(id: id, name: 'p$id', imageUrl: 'u$id');

PokemonPage _page(
  List<int> ids, {
  int offset = 0,
  bool hasMore = true,
  bool fromCache = false,
}) => PokemonPage(
  items: ids.map(_p).toList(),
  total: 100,
  offset: offset,
  hasMore: hasMore,
  fromCache: fromCache,
);

void main() {
  late _MockGetPokemonPage useCase;

  setUpAll(() {
    registerFallbackValue(const GetPokemonPageParams(limit: 1, offset: 0));
  });

  setUp(() => useCase = _MockGetPokemonPage());

  void stub(Result<PokemonPage> r) =>
      when(() => useCase(any())).thenAnswer((_) async => r);

  const first = GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 0);

  group('PokedexCubit', () {
    blocTest<PokedexCubit, PokedexState>(
      'loadInitial succeeds',
      setUp: () => stub(right(_page([1, 2]))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      expect: () => [
        const PokedexState(status: PokedexStatus.loading),
        PokedexState(status: PokedexStatus.success, items: [_p(1), _p(2)]),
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
      setUp: () => stub(right(_page([], hasMore: false))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      verify: (c) {
        expect(c.state.status, PokedexStatus.success);
        expect(c.state.isEmpty, isTrue);
      },
    );

    blocTest<PokedexCubit, PokedexState>(
      'fromCache propagates',
      setUp: () => stub(right(_page([1], fromCache: true))),
      build: () => PokedexCubit(useCase),
      act: (c) => c.loadInitial(),
      verify: (c) => expect(c.state.fromCache, isTrue),
    );

    blocTest<PokedexCubit, PokedexState>(
      'loadMore concatenates and uses the next offset',
      setUp: () {
        when(
          () => useCase(first),
        ).thenAnswer((_) async => right<Failure, PokemonPage>(_page([1, 2])));
        when(
          () => useCase(
            const GetPokemonPageParams(limit: ApiConstants.pageSize, offset: 2),
          ),
        ).thenAnswer(
          (_) async => right<Failure, PokemonPage>(_page([3, 4], offset: 2)),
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
      setUp: () => stub(right(_page([1], hasMore: false))),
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
        when(
          () => useCase(first),
        ).thenAnswer((_) async => right<Failure, PokemonPage>(_page([1, 2])));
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
              : right(_page([1]));
        });
      },
      build: () => PokedexCubit(useCase),
      act: (c) async {
        await c.loadInitial();
        await c.retry();
      },
      verify: (c) {
        expect(c.state.status, PokedexStatus.success);
        expect(c.state.items, [_p(1)]);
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
            _page(calls == 1 ? [1] : [2], offset: calls == 1 ? 0 : 1),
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
          return right(calls == 1 ? _page([1, 2]) : _page([2, 3], offset: 2));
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
      setUp: () => stub(right(_page([9]))),
      build: () => PokedexCubit(useCase),
      seed: () =>
          PokedexState(status: PokedexStatus.success, items: [_p(1), _p(2)]),
      act: (c) => c.refresh(),
      expect: () => [
        PokedexState(status: PokedexStatus.success, items: [_p(9)]),
      ],
    );
  });
}

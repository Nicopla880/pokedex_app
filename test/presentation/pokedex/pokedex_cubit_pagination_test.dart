import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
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

  group('PokedexCubit pagination and races', () {
    test(
      'closing the cubit while a request is pending does not throw',
      () async {
        final completer = Completer<Result<PokemonPage>>();
        when(() => useCase(any())).thenAnswer((_) => completer.future);
        final cubit = PokedexCubit(useCase);

        final future = cubit.loadInitial();
        await cubit.close();
        completer.complete(right(testPage([1])));

        await expectLater(future, completes);
        expect(cubit.state.status, PokedexStatus.loading);
      },
    );

    test('closing while loadMore is pending does not throw', () async {
      final completer = Completer<Result<PokemonPage>>();
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) {
        calls++;
        return calls == 1
            ? Future.syncValue(right(testPage([1])))
            : completer.future;
      });
      final cubit = PokedexCubit(useCase);
      await cubit.loadInitial();

      final future = cubit.loadMore();
      await cubit.close();
      completer.complete(left(const NetworkFailure()));

      await expectLater(future, completes);
    });

    test('loadMore is blocked by a pagination error until retry', () async {
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) async {
        calls++;
        if (calls == 2) return left(const NetworkFailure());
        return right(testPage([calls], offset: calls - 1));
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);

      await cubit.loadInitial();
      await cubit.loadMore();
      expect(cubit.state.paginationError, isNotNull);
      expect(calls, 2);

      await cubit.loadMore();
      expect(calls, 2);

      await cubit.retry();
      expect(calls, 3);
      expect(cubit.state.paginationError, isNull);
      expect(cubit.state.items.map((e) => e.id), [1, 3]);
    });

    test('a stale loadMore is discarded after a refresh', () async {
      final more = Completer<Result<PokemonPage>>();
      final params = <GetPokemonPageParams>[];
      when(() => useCase(any())).thenAnswer((i) {
        final p = i.positionalArguments.first as GetPokemonPageParams;
        params.add(p);
        if (params.length == 2) return more.future;
        return Future.syncValue(right(testPage([params.length * 10])));
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);
      await cubit.loadInitial();

      final moreFuture = cubit.loadMore();
      expect(cubit.state.status, PokedexStatus.loadingMore);
      await cubit.refresh();
      expect(cubit.state.items.map((e) => e.id), [30]);

      more.complete(right(testPage([99], offset: 1)));
      await moreFuture;

      expect(cubit.state.items.map((e) => e.id), [30]);
      expect(cubit.state.status, PokedexStatus.success);
      await cubit.loadMore();
      expect(params.last.offset, 1);
    });

    test('loadMore is ignored while a refresh is in flight', () async {
      final refreshing = Completer<Result<PokemonPage>>();
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) {
        calls++;
        return calls == 2
            ? refreshing.future
            : Future.syncValue(right(testPage([1])));
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);
      await cubit.loadInitial();

      final future = cubit.refresh();
      await cubit.loadMore();
      expect(calls, 2);

      refreshing.complete(right(testPage([5])));
      await future;
      expect(cubit.state.items.map((e) => e.id), [5]);
    });

    test('refresh is ignored while refreshing', () async {
      final refreshing = Completer<Result<PokemonPage>>();
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) {
        calls++;
        return calls == 2
            ? refreshing.future
            : Future.syncValue(right(testPage([1])));
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);
      await cubit.loadInitial();

      final first = cubit.refresh();
      await cubit.refresh();
      expect(calls, 2);

      refreshing.complete(right(testPage([7])));
      await first;
      expect(cubit.state.items.map((e) => e.id), [7]);
    });

    test('fromCache is sticky across loadMore and reset by refresh', () async {
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) async {
        calls++;
        return right(
          testPage(
            [calls],
            offset: calls == 3 ? 0 : calls - 1,
            fromCache: calls == 1,
          ),
        );
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);

      await cubit.loadInitial();
      expect(cubit.state.fromCache, isTrue);
      await cubit.loadMore();
      expect(cubit.state.fromCache, isTrue);
      await cubit.refresh();
      expect(cubit.state.fromCache, isFalse);
    });

    test('a failed refresh keeps the list and retry refreshes again', () async {
      var calls = 0;
      when(() => useCase(any())).thenAnswer((_) async {
        calls++;
        if (calls == 2) return left(const NetworkFailure());
        return right(testPage([calls]));
      });
      final cubit = PokedexCubit(useCase);
      addTearDown(cubit.close);

      await cubit.loadInitial();
      await cubit.refresh();
      expect(cubit.state.paginationError, isNotNull);
      expect(cubit.state.items.map((e) => e.id), [1]);

      await cubit.retry();
      expect(cubit.state.paginationError, isNull);
      expect(cubit.state.items.map((e) => e.id), [3]);
    });
  });
}

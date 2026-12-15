import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/core/usecase/usecase.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';

class _MockSearch extends Mock implements UseCase<List<Pokemon>, String>;

const _pikachu = Pokemon(id: 25, name: 'pikachu', imageUrl: 'img');
const _raichu = Pokemon(id: 26, name: 'raichu', imageUrl: 'img');
const _debounce = Duration(milliseconds: 20);
const _settle = Duration(milliseconds: 80);

void main() {
  late _MockSearch search;

  setUp(() => search = _MockSearch());

  SearchCubit build() => SearchCubit(search, debounce: _debounce);

  void stub(String q, Result<List<Pokemon>> r) =>
      when(() => search(q)).thenAnswer((_) async => r);

  blocTest<SearchCubit, SearchState>(
    'fast typing is collapsed into a single search',
    setUp: () => stub('pikachu', right(const [_pikachu])),
    build: build,
    act: (c) async {
      c
        ..onQueryChanged('p')
        ..onQueryChanged('pi')
        ..onQueryChanged('pikachu');
    },
    wait: _settle,
    verify: (_) {
      verify(() => search('pikachu')).called(1);
      verifyNever(() => search('p'));
      verifyNever(() => search('pi'));
    },
    expect: () => const [
      SearchState(query: 'p'),
      SearchState(query: 'pi'),
      SearchState(query: 'pikachu'),
      SearchState(status: SearchStatus.loading, query: 'pikachu'),
      SearchState(
        status: SearchStatus.success,
        query: 'pikachu',
        results: [_pikachu],
      ),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'blank query returns to idle immediately and cancels the pending search',
    build: build,
    act: (c) {
      c
        ..onQueryChanged('pika')
        ..onQueryChanged('   ');
    },
    wait: _settle,
    expect: () => const [SearchState(query: 'pika'), SearchState()],
    verify: (_) => verifyNever(() => search(any())),
  );

  blocTest<SearchCubit, SearchState>(
    'empty results are a success with an empty list',
    setUp: () => stub('zzz', right(const [])),
    build: build,
    act: (c) => c.onQueryChanged('zzz'),
    wait: _settle,
    expect: () => const [
      SearchState(query: 'zzz'),
      SearchState(status: SearchStatus.loading, query: 'zzz'),
      SearchState(status: SearchStatus.success, query: 'zzz'),
    ],
  );

  blocTest<SearchCubit, SearchState>(
    'failure then retry re-runs the last query without debounce',
    setUp: () {
      var calls = 0;
      when(() => search('pika')).thenAnswer(
        (_) async => calls++ == 0
            ? left(const NetworkFailure())
            : right(const [_pikachu]),
      );
    },
    build: build,
    act: (c) async {
      c.onQueryChanged('pika');
      await Future<void>.delayed(_settle);
      await c.retry();
    },
    expect: () => const [
      SearchState(query: 'pika'),
      SearchState(status: SearchStatus.loading, query: 'pika'),
      SearchState(
        status: SearchStatus.failure,
        query: 'pika',
        errorMessage: 'No internet connection',
      ),
      SearchState(status: SearchStatus.loading, query: 'pika'),
      SearchState(
        status: SearchStatus.success,
        query: 'pika',
        results: [_pikachu],
      ),
    ],
  );

  test('a slow older search never overwrites a newer one', () async {
    final slow = Completer<Result<List<Pokemon>>>();
    when(() => search('pi')).thenAnswer((_) => slow.future);
    stub('rai', right(const [_raichu]));
    final cubit = build()..onQueryChanged('pi');
    await Future<void>.delayed(_settle);
    expect(cubit.state.status, SearchStatus.loading);

    cubit.onQueryChanged('rai');
    await Future<void>.delayed(_settle);
    expect(cubit.state.results, [_raichu]);

    slow.complete(right(const [_pikachu]));
    await Future<void>.delayed(_settle);
    expect(cubit.state.query, 'rai');
    expect(cubit.state.results, [_raichu]);
    await cubit.close();
  });

  test('blank query while a search is in flight ignores its result', () async {
    final slow = Completer<Result<List<Pokemon>>>();
    when(() => search('pi')).thenAnswer((_) => slow.future);
    final cubit = build()..onQueryChanged('pi');
    await Future<void>.delayed(_settle);
    cubit.onQueryChanged('');
    slow.complete(right(const [_pikachu]));
    await Future<void>.delayed(_settle);
    expect(cubit.state, const SearchState());
    await cubit.close();
  });

  test('clear resets to idle', () async {
    stub('pi', right(const [_pikachu]));
    final cubit = build()..onQueryChanged('pi');
    await Future<void>.delayed(_settle);
    expect(cubit.state.status, SearchStatus.success);
    cubit.clear();
    expect(cubit.state, const SearchState());
    await cubit.close();
  });

  test('closing cancels the timer and ignores pending results', () async {
    final slow = Completer<Result<List<Pokemon>>>();
    when(() => search('pi')).thenAnswer((_) => slow.future);
    final cubit = build()..onQueryChanged('pi');
    await Future<void>.delayed(_settle);
    await cubit.close();
    slow.complete(right(const [_pikachu]));
    await Future<void>.delayed(_settle);
    expect(cubit.isClosed, isTrue);

    final pending = build()..onQueryChanged('rai');
    await pending.close();
    await Future<void>.delayed(_settle);
    verifyNever(() => search('rai'));
  });
}

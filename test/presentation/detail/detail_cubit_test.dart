import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';

class _MockGetPokemonDetail extends Mock implements GetPokemonDetail;

const _detail = PokemonDetail(
  id: 25,
  name: 'pikachu',
  imageUrl: 'u',
  heightDm: 4,
  weightHg: 60,
  types: ['electric'],
  abilities: ['static'],
  stats: [PokemonStat(name: 'hp', value: 35)],
);

void main() {
  late _MockGetPokemonDetail useCase;

  setUp(() => useCase = _MockGetPokemonDetail());

  group('DetailCubit', () {
    blocTest<DetailCubit, DetailState>(
      'load: loading -> success',
      setUp: () =>
          when(() => useCase(25)).thenAnswer((_) async => right(_detail)),
      build: () => DetailCubit(useCase),
      act: (c) => c.load(25),
      expect: () => const [
        DetailState(status: DetailStatus.loading),
        DetailState(status: DetailStatus.success, detail: _detail),
      ],
    );

    blocTest<DetailCubit, DetailState>(
      'load: loading -> failure',
      setUp: () =>
          when(() => useCase(25))
              .thenAnswer((_) async => left(const NotFoundFailure())),
      build: () => DetailCubit(useCase),
      act: (c) => c.load(25),
      expect: () => const [
        DetailState(status: DetailStatus.loading),
        DetailState(status: DetailStatus.failure, errorMessage: 'Not found'),
      ],
    );

    blocTest<DetailCubit, DetailState>(
      'retry reloads the same id',
      setUp: () {
        var calls = 0;
        when(() => useCase(25)).thenAnswer((_) async {
          calls++;
          return calls == 1 ? left(const NetworkFailure()) : right(_detail);
        });
      },
      build: () => DetailCubit(useCase),
      act: (c) async {
        await c.load(25);
        await c.retry();
      },
      verify: (c) {
        expect(c.state.status, DetailStatus.success);
        verify(() => useCase(25)).called(2);
      },
    );

    test(
      'closing while pending then completing does not throw or emit',
      () async {
        final completer = Completer<Either<Failure, PokemonDetail>>();
        when(() => useCase(25)).thenAnswer((_) => completer.future);
        final cubit = DetailCubit(useCase);
        final emitted = <DetailState>[];
        final sub = cubit.stream.listen(emitted.add);

        final pending = cubit.load(25);
        await Future<void>.delayed(Duration.zero);
        await cubit.close();
        completer.complete(right(_detail));

        await expectLater(pending, completes);
        await sub.cancel();
        expect(emitted, const [DetailState(status: DetailStatus.loading)]);
      },
    );

    test('title prefers loaded name, then list name, then number', () {
      expect(const DetailState().title(25), '#025');
      expect(const DetailState().title(25, fallbackName: 'pikachu'), 'Pikachu');
      expect(
        const DetailState(
          status: DetailStatus.success,
          detail: _detail,
        ).title(25),
        'Pikachu',
      );
    });

    blocTest<DetailCubit, DetailState>(
      'retry without a previous load does nothing',
      build: () => DetailCubit(useCase),
      act: (c) => c.retry(),
      expect: () => <DetailState>[],
    );
  });
}

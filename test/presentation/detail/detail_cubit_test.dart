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
        DetailState(
          status: DetailStatus.failure,
          errorMessage: 'No encontrado',
        ),
      ],
    );

    blocTest<DetailCubit, DetailState>(
      'retry vuelve a cargar el mismo id',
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

    blocTest<DetailCubit, DetailState>(
      'retry sin load previo no hace nada',
      build: () => DetailCubit(useCase),
      act: (c) => c.retry(),
      expect: () => <DetailState>[],
    );
  });
}

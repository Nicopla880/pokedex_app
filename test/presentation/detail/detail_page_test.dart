import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class _MockDetailCubit extends MockCubit<DetailState> implements DetailCubit;

PokemonDetail _detail({bool fromCache = false}) => PokemonDetail(
  id: 25,
  name: 'pikachu',
  imageUrl: '',
  heightDm: 4,
  weightHg: 60,
  types: const ['electric'],
  abilities: const ['static'],
  stats: const [
    PokemonStat(name: 'hp', value: 35),
    PokemonStat(name: 'special-attack', value: 50),
  ],
  fromCache: fromCache,
);

void main() {
  late _MockDetailCubit cubit;

  setUp(() => cubit = _MockDetailCubit());

  Future<void> pump(
    WidgetTester tester,
    DetailState state, {
    String? name,
  }) async {
    when(() => cubit.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DetailCubit>.value(
          value: cubit,
          child: DetailPage(id: 25, name: name),
        ),
      ),
    );
  }

  testWidgets('loading shows loader and number title', (tester) async {
    await pump(tester, const DetailState(status: DetailStatus.loading));
    expect(find.byType(AppLoader), findsOneWidget);
    expect(find.text('#025'), findsOneWidget);
  });

  testWidgets('shows the name from the list while loading', (tester) async {
    await pump(
      tester,
      const DetailState(status: DetailStatus.loading),
      name: 'pikachu',
    );
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('#025'), findsNothing);
  });

  testWidgets('failure shows message and retry calls cubit', (tester) async {
    when(() => cubit.retry()).thenAnswer((_) async {});
    await pump(
      tester,
      const DetailState(status: DetailStatus.failure, errorMessage: 'Boom'),
    );
    expect(find.text('Boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.retry()).called(1);
  });

  testWidgets('success shows name, types and readable stat labels', (
    tester,
  ) async {
    await pump(
      tester,
      DetailState(status: DetailStatus.success, detail: _detail()),
    );
    expect(find.text('Pikachu'), findsWidgets);
    expect(find.text('HP'), findsOneWidget);
    expect(find.text('Special Attack'), findsOneWidget);
    expect(find.text('special-attack'), findsNothing);
    expect(find.byType(PokemonTypeChip), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('shows offline banner when fromCache', (tester) async {
    await pump(
      tester,
      DetailState(
        status: DetailStatus.success,
        detail: _detail(fromCache: true),
      ),
    );
    expect(find.byType(OfflineBanner), findsOneWidget);
  });
}

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class _MockPokedexCubit extends MockCubit<PokedexState> implements PokedexCubit;

class _MockSearchCubit extends MockCubit<SearchState> implements SearchCubit;

List<Pokemon> _items(int n) => [
  for (var i = 1; i <= n; i++) Pokemon(id: i, name: 'p$i', imageUrl: ''),
];

void main() {
  late _MockPokedexCubit cubit;
  late _MockSearchCubit search;

  setUpAll(() => registerFallbackValue(const PokedexState()));

  setUp(() {
    cubit = _MockPokedexCubit();
    search = _MockSearchCubit();
    when(() => search.state).thenReturn(const SearchState());
    when(() => cubit.loadMore()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, PokedexState state) async {
    when(() => cubit.state).thenReturn(state);
    whenListen(cubit, const Stream<PokedexState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<PokedexCubit>.value(value: cubit),
            BlocProvider<SearchCubit>.value(value: search),
          ],
          child: const PokedexPage(),
        ),
      ),
    );
    await tester.pump();
  }

  PokedexState success({
    int n = 4,
    bool hasMore = true,
    bool fromCache = false,
    PokedexStatus status = PokedexStatus.success,
    String? paginationError,
  }) => PokedexState(
    status: status,
    items: _items(n),
    hasMore: hasMore,
    fromCache: fromCache,
    paginationError: paginationError,
  );

  testWidgets('shows the grid skeleton while loading', (tester) async {
    await pump(tester, const PokedexState(status: PokedexStatus.loading));
    expect(find.byType(PokemonGridSkeleton), findsOneWidget);
    expect(find.byType(AppLoader), findsNothing);
  });

  testWidgets('error view retries', (tester) async {
    await pump(
      tester,
      const PokedexState(status: PokedexStatus.failure, errorMessage: 'Boom'),
    );
    expect(find.text('Boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.retry()).called(1);
  });

  testWidgets('empty state', (tester) async {
    await pump(tester, const PokedexState(status: PokedexStatus.success));
    expect(find.byType(AppEmptyView), findsOneWidget);
  });

  testWidgets('success shows the grid without banner', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, success(hasMore: false));
    expect(find.byType(PokemonGrid), findsOneWidget);
    expect(find.byType(PokemonCard), findsWidgets);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('footer spinner while loading more', (tester) async {
    await pump(tester, success(status: PokedexStatus.loadingMore));
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('footer retry on pagination error', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, success(paginationError: 'Server error'));
    expect(find.text('Server error'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => cubit.retry()).called(1);
    verifyNever(() => cubit.loadMore());
  });

  testWidgets('offline banner', (tester) async {
    await pump(tester, success(fromCache: true));
    expect(find.byType(OfflineBanner), findsOneWidget);
  });

  testWidgets('short content triggers loadMore after layout', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, success(n: 2));
    await tester.pump();
    verify(() => cubit.loadMore()).called(greaterThanOrEqualTo(1));
  });

  testWidgets('does not trigger loadMore without more pages or on error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, success(n: 2, hasMore: false));
    await tester.pump();
    verifyNever(() => cubit.loadMore());
  });

  testWidgets('does not trigger loadMore with a pagination error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, success(n: 2, paginationError: 'x'));
    await tester.pump();
    verifyNever(() => cubit.loadMore());
  });
}

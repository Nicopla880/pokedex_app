import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

class _MockPokedexCubit extends MockCubit<PokedexState> implements PokedexCubit;

class _MockSearchCubit extends MockCubit<SearchState> implements SearchCubit;

List<Pokemon> _items(int n) => [
  for (var i = 1; i <= n; i++) Pokemon(id: i, name: 'p$i', imageUrl: ''),
];

void main() {
  late _MockPokedexCubit pokedex;
  late _MockSearchCubit search;
  late GoRouter router;

  setUp(() {
    pokedex = _MockPokedexCubit();
    search = _MockSearchCubit();
    when(() => pokedex.state).thenReturn(
      PokedexState(
        status: PokedexStatus.success,
        items: _items(3),
        hasMore: false,
      ),
    );
    when(() => pokedex.loadMore()).thenAnswer((_) async {});
    when(() => search.state).thenReturn(const SearchState());
    when(() => search.onQueryChanged(any())).thenReturn(null);
    when(() => search.clear()).thenReturn(null);
    when(() => search.retry()).thenAnswer((_) async {});
    router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<PokedexCubit>.value(value: pokedex),
              BlocProvider<SearchCubit>.value(value: search),
            ],
            child: const PokedexPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.detail,
          builder: (_, state) => Scaffold(body: Text('detail ${state.extra}')),
        ),
      ],
    );
  });

  tearDown(() => router.dispose());

  Future<void> pump(WidgetTester tester, [SearchState? state]) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (state != null) when(() => search.state).thenReturn(state);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
  }

  Future<void> openAndType(WidgetTester tester, String text) async {
    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  testWidgets('search icon shows the field with hint', (tester) async {
    await pump(tester);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search by name or number'), findsOneWidget);
    expect(find.bySemanticsLabel('Search Pokémon'), findsOneWidget);
  });

  testWidgets('typing calls onQueryChanged; clear button empties it', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    expect(find.byTooltip('Clear'), findsNothing);
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump();
    verify(() => search.onQueryChanged('pika')).called(1);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    verify(() => search.onQueryChanged('')).called(1);
    expect(find.text('pika'), findsNothing);
    expect(find.byType(PokemonGrid), findsOneWidget);
  });

  testWidgets('closing search restores the list and calls clear', (
    tester,
  ) async {
    await pump(tester);
    await openAndType(tester, 'pika');
    expect(find.byType(PokemonGrid), findsNothing);
    await tester.tap(find.byTooltip('Close search'));
    await tester.pump();
    verify(() => search.clear()).called(1);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(PokemonGrid), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
  });

  testWidgets('Escape closes search mode', (tester) async {
    await pump(tester);
    await openAndType(tester, 'pika');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    verify(() => search.clear()).called(1);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('system back closes search instead of leaving', (tester) async {
    await pump(tester);
    await openAndType(tester, 'pika');
    await tester.binding.handlePopRoute();
    await tester.pump();
    verify(() => search.clear()).called(1);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(PokedexPage), findsOneWidget);
  });

  testWidgets('loading shows the skeleton', (tester) async {
    await pump(tester, const SearchState(status: SearchStatus.loading));
    await openAndType(tester, 'pika');
    expect(find.byType(PokemonGridSkeleton), findsOneWidget);
    expect(find.byType(PokemonGrid), findsNothing);
  });

  testWidgets('idle with a pending query never shows the main list', (
    tester,
  ) async {
    await pump(tester);
    await openAndType(tester, 'pika');
    expect(find.byType(PokemonGrid), findsNothing);
    expect(find.byType(PokemonGridSkeleton), findsOneWidget);
  });

  testWidgets('success shows a card per result and announces the count', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      SearchState(status: SearchStatus.success, query: 'p', results: _items(5)),
    );
    await openAndType(tester, 'p');
    expect(find.byType(PokemonCard), findsNWidgets(5));
    expect(find.bySemanticsLabel('5 results'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('empty success shows the query', (tester) async {
    await pump(
      tester,
      const SearchState(status: SearchStatus.success, query: 'zzz'),
    );
    await openAndType(tester, 'zzz');
    expect(find.text('No Pokémon match "zzz"'), findsOneWidget);
    expect(find.byIcon(Icons.search_off), findsOneWidget);
  });

  testWidgets('failure shows retry that calls retry()', (tester) async {
    await pump(
      tester,
      const SearchState(
        status: SearchStatus.failure,
        query: 'p',
        errorMessage: 'Boom',
      ),
    );
    await openAndType(tester, 'p');
    expect(find.text('Boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => search.retry()).called(1);
  });

  testWidgets('tapping a result opens the detail route', (tester) async {
    await pump(
      tester,
      SearchState(status: SearchStatus.success, query: 'p', results: _items(2)),
    );
    await openAndType(tester, 'p');
    await tester.tap(find.byType(PokemonCard).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('detail p1'), findsOneWidget);
  });
}

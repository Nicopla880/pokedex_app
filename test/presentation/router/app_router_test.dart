import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_cubit.dart';
import 'package:pokedex_app/presentation/detail/cubit/detail_state.dart';
import 'package:pokedex_app/presentation/detail/detail_page.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_cubit.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/pokedex_page.dart';
import 'package:pokedex_app/presentation/router/app_router.dart';
import 'package:pokedex_app/presentation/router/not_found_page.dart';
import 'package:pokedex_app/presentation/search/cubit/search_cubit.dart';
import 'package:pokedex_app/presentation/search/cubit/search_state.dart';

class _MockDetailCubit extends MockCubit<DetailState> implements DetailCubit;

class _MockPokedexCubit extends MockCubit<PokedexState> implements PokedexCubit;

class _MockSearchCubit extends MockCubit<SearchState> implements SearchCubit;

void main() {
  late GoRouter router;

  setUp(() {
    final detail = _MockDetailCubit();
    when(() => detail.state).thenReturn(const DetailState());
    when(() => detail.load(any())).thenAnswer((_) async {});
    final pokedex = _MockPokedexCubit();
    when(() => pokedex.state).thenReturn(const PokedexState());
    when(pokedex.loadInitial).thenAnswer((_) async {});
    final search = _MockSearchCubit();
    when(() => search.state).thenReturn(const SearchState());
    GetIt.I
      ..registerFactory<DetailCubit>(() => detail)
      ..registerFactory<PokedexCubit>(() => pokedex)
      ..registerFactory<SearchCubit>(() => search);
    router = buildRouter();
  });

  tearDown(() async {
    router.dispose();
    await GetIt.I.reset();
  });

  Future<void> start(WidgetTester tester, String location) async {
    router.go(location);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
  }

  testWidgets('invalid id shows not-found screen', (tester) async {
    await start(tester, '/pokemon/abc');
    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(find.byType(DetailPage), findsNothing);
  });

  testWidgets('non-positive id shows not-found screen', (tester) async {
    await start(tester, '/pokemon/0');
    expect(find.byType(NotFoundPage), findsOneWidget);
  });

  testWidgets('unknown route shows not-found screen', (tester) async {
    await start(tester, '/nope');
    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(find.text('Go to Pokédex'), findsOneWidget);
  });

  testWidgets('not-found action goes home', (tester) async {
    await start(tester, '/nope');
    await tester.tap(find.text('Go to Pokédex'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PokedexPage), findsOneWidget);
  });

  testWidgets('/pokemon/25 builds DetailPage', (tester) async {
    await start(tester, AppRoutes.detailPath(25));
    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(NotFoundPage), findsNothing);
  });

  testWidgets('back button on deep-linked detail goes home', (tester) async {
    await start(tester, AppRoutes.detailPath(25));
    expect(router.canPop(), isFalse);
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PokedexPage), findsOneWidget);
    expect(find.byType(DetailPage), findsNothing);
  });

  testWidgets('detail route uses a fade transition page', (tester) async {
    await start(tester, AppRoutes.detailPath(25));
    expect(find.byType(DetailPage), findsOneWidget);
    final route = ModalRoute.of(tester.element(find.byType(DetailPage)))!;
    expect(route.transitionDuration, const Duration(milliseconds: 250));
    expect(find.byType(FadeTransition), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('not-found route uses the same transition page', (tester) async {
    await start(tester, '/nope');
    final route = ModalRoute.of(tester.element(find.byType(NotFoundPage)))!;
    expect(route.transitionDuration, const Duration(milliseconds: 250));
  });

  testWidgets('pushing detail from the list keeps the Hero working', (
    tester,
  ) async {
    await start(tester, AppRoutes.home);
    unawaited(router.push<void>(AppRoutes.detailPath(25)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(DetailPage), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}

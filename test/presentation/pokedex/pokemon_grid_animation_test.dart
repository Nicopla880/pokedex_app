import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';

PokedexState _state(int n) => PokedexState(
  status: PokedexStatus.success,
  items: [
    for (var i = 1; i <= n; i++) Pokemon(id: i, name: 'p$i', imageUrl: ''),
  ],
  hasMore: false,
);

Widget _app(PokedexState state, {bool reduce = false}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
    child: child!,
  ),
  home: Scaffold(
    body: PokemonGrid(
      state: state,
      onLoadMore: () {},
      onRefresh: () async {},
      onRetry: () {},
      onTap: (_) {},
    ),
  ),
);

/// Opacity of the entry wrapper of item [id]; 1 when it is not animated.
double _opacity(WidgetTester tester, int id) {
  final finder = find.descendant(
    of: find.byKey(ValueKey('grid-entry-$id')),
    matching: find.byType(Opacity),
  );
  if (finder.evaluate().isEmpty) return 1;
  return tester.widget<Opacity>(finder).opacity;
}

void main() {
  setUp(() {});

  testWidgets('cards fade in once and do not replay after scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_state(40)));
    expect(_opacity(tester, 1), 0);
    await tester.pump(const Duration(milliseconds: 150));
    expect(_opacity(tester, 1), inExclusiveRange(0, 1));
    // The next card starts a bit later (staggered).
    expect(_opacity(tester, 2), lessThan(_opacity(tester, 1)));
    await tester.pump(const Duration(seconds: 1));
    expect(_opacity(tester, 1), 1);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('grid-entry-1')), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 6000));
    await tester.pump();
    expect(find.byKey(const ValueKey('grid-entry-1')), findsOneWidget);
    expect(_opacity(tester, 1), 1);
  });

  testWidgets('refresh with already seen ids does not replay', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_state(6)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(_app(_state(6)));
    await tester.pump();
    expect(_opacity(tester, 1), 1);
    // Only the newly added batch animates.
    await tester.pumpWidget(_app(_state(8)));
    await tester.pump();
    expect(_opacity(tester, 1), 1);
    expect(_opacity(tester, 7), 0);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('reduced motion renders the final state immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_state(6), reduce: true));
    expect(_opacity(tester, 1), 1);
    expect(find.byType(Opacity), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    ThemeMode mode = ThemeMode.light,
    bool reduce = false,
  }) => tester.pumpWidget(
    MaterialApp(
      themeMode: mode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: c!,
      ),
      home: Scaffold(body: child),
    ),
  );

  testWidgets('grid skeleton uses the responsive columns', (tester) async {
    for (final (width, columns) in [(400.0, 2), (800.0, 3), (1100.0, 4)]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester, const PokemonGridSkeleton());
      await tester.pump(const Duration(milliseconds: 100));
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, columns);
      expect(delegate.mainAxisExtent, PokemonGridLayout.cardExtent);
      expect(find.byType(Shimmer), findsOneWidget);
    }
  });

  testWidgets('skeleton works in dark mode', (tester) async {
    await pump(tester, const PokemonGridSkeleton(), mode: ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AppSkeletonBox), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion renders a static skeleton', (tester) async {
    await pump(tester, const PokemonGridSkeleton(), reduce: true);
    expect(find.byType(Shimmer), findsNothing);
    expect(find.byType(AppSkeletonBox), findsWidgets);
    await tester.pumpAndSettle();
  });

  testWidgets('skeleton is announced as loading', (tester) async {
    await pump(tester, const PokemonGridSkeleton());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Loading Pokémon'), findsOneWidget);
  });
}

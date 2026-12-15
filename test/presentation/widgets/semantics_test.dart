import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  const pokemon = Pokemon(id: 25, name: 'pikachu', imageUrl: '');

  testWidgets('PokemonCard is one button node with a clear label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 250,
            child: PokemonCard(pokemon: pokemon, onTap: () => taps++),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(PokemonCard));
    expect(node.label, 'Pikachu, number 25');
    expect(node.flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel('Pikachu, number 25'), findsOneWidget);
    expect(find.bySemanticsLabel('#025'), findsNothing);
    var children = 0;
    node.visitChildren((_) {
      children++;
      return true;
    });
    expect(children, 0);
    tester.semantics.tap(find.semantics.byLabel('Pikachu, number 25'));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('type chip and stat bar have clear labels', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              PokemonTypeChip(type: 'electric'),
              StatBar(label: 'HP', value: 45),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Electric type'), findsOneWidget);
    expect(find.bySemanticsLabel('HP, 45 out of 255'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    handle.dispose();
  });

  testWidgets('error and empty views are live regions', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppErrorView(message: 'Failed', onRetry: () {}),
              const AppEmptyView(message: 'Nothing here'),
            ],
          ),
        ),
      ),
    );
    for (final label in ['Failed', 'Nothing here']) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.flagsCollection.isLiveRegion, isTrue);
    }
    expect(find.bySemanticsLabel('Retry'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('error view shows an icon and a tonal retry button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorView(message: 'Failed', onRetry: () {}),
        ),
      ),
    );
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}

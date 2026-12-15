import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/pokedex/cubit/pokedex_state.dart';
import 'package:pokedex_app/presentation/pokedex/widgets/pokemon_grid.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  const pokemon = Pokemon(id: 25, name: 'pikachu', imageUrl: '');

  testWidgets('shows capitalized name and number', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 250,
            child: PokemonCard(pokemon: pokemon, onTap: () {}),
          ),
        ),
      ),
    );

    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('#025'), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);
  });

  testWidgets('fires onTap', (tester) async {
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

    await tester.tap(find.byType(PokemonCard));
    expect(taps, 1);
  });

  testWidgets('grid cards do not overflow with FixedTextScale at OS 2.0', (
    tester,
  ) async {
    for (final width in [360.0, 800.0, 1400.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: FixedTextScale(
              child: Scaffold(
                body: PokemonGrid(
                  state: const PokedexState(
                    status: PokedexStatus.success,
                    items: [
                      Pokemon(
                        id: 1,
                        name: 'bulbasaur-with-a-very-long-name',
                        imageUrl: '',
                      ),
                      pokemon,
                    ],
                    hasMore: false,
                  ),
                  onLoadMore: () {},
                  onRefresh: () async {},
                  onRetry: () {},
                  onTap: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PokemonCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    }
  });
}

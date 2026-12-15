import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/domain/entities/pokemon.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  const pokemon = Pokemon(id: 25, name: 'pikachu', imageUrl: '');

  testWidgets('muestra nombre capitalizado y número', (tester) async {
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

  testWidgets('dispara onTap', (tester) async {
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
}

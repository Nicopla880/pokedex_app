import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  testWidgets('ignores the OS text scale', (tester) async {
    TextScaler? seen;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: FixedTextScale(
          child: Builder(
            builder: (context) {
              seen = MediaQuery.textScalerOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen, TextScaler.noScaling);
  });

  testWidgets('MaterialApp builder locks the text scale', (tester) async {
    TextScaler? seen;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
        child: MaterialApp(
          builder: (context, child) => FixedTextScale(child: child!),
          home: Builder(
            builder: (context) {
              seen = MediaQuery.textScalerOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen, TextScaler.noScaling);
  });
}

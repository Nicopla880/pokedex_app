import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required int items,
    double width = 400,
  }) async {
    tester.view
      ..physicalSize = Size(width, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScrollFade(
            child: ListView(
              children: [
                for (var i = 0; i < items; i++)
                  SizedBox(height: 100, child: Text('item $i')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double? fadeOpacity(WidgetTester tester) {
    final finder = find.byKey(ScrollFade.overlayKey);
    if (finder.evaluate().isEmpty) return null;
    return tester.widget<AnimatedOpacity>(finder).opacity;
  }

  testWidgets('shows the fade when there is more content below', (
    tester,
  ) async {
    await pump(tester, items: 20);
    expect(fadeOpacity(tester), 1);
  });

  testWidgets('hides the fade when the content fits', (tester) async {
    await pump(tester, items: 2);
    expect(fadeOpacity(tester), 0);
  });

  testWidgets('hides the fade at the end of the scroll', (tester) async {
    await pump(tester, items: 20);
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(fadeOpacity(tester), 0);
  });

  testWidgets('shows the fade again after scrolling back up', (tester) async {
    await pump(tester, items: 20);
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 5000));
    await tester.pumpAndSettle();
    expect(fadeOpacity(tester), 1);
  });

  testWidgets('is not drawn on desktop widths', (tester) async {
    await pump(tester, items: 20, width: 1200);
    expect(fadeOpacity(tester), isNull);
  });

  testWidgets('does not block taps on the content below it', (tester) async {
    await pump(tester, items: 20);
    expect(
      find.ancestor(
        of: find.byKey(ScrollFade.overlayKey),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  Future<ScreenSize> sizeAt(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 800);
    addTearDown(tester.view.reset);
    late ScreenSize result;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ResponsiveBuilder(
          builder: (_, size) {
            result = size;
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('ResponsiveBuilder según ancho', (tester) async {
    expect(await sizeAt(tester, 400), ScreenSize.mobile);
    expect(await sizeAt(tester, 700), ScreenSize.tablet);
    expect(await sizeAt(tester, 1200), ScreenSize.desktop);
  });

  test('gridColumnsFor', () {
    expect(gridColumnsFor(360), 2);
    expect(gridColumnsFor(600), 3);
    expect(gridColumnsFor(1024), 4);
    expect(gridColumnsFor(1600), 5);
  });
}

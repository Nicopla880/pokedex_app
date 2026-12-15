import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/presentation/widgets/widgets.dart';

void main() {
  testWidgets('the retry button calls the callback', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorView(message: 'Failed', onRetry: () => retries++),
        ),
      ),
    );

    expect(find.text('Failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });
}

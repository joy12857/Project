import 'package:flutter_test/flutter_test.dart';
import 'package:tm/main.dart';

void main() {

  testWidgets(
    'TM app loads successfully',
    (WidgetTester tester) async {

      await tester.pumpWidget(
        const TM(),
      );

      expect(
        find.text('TASK MANAGER'),
        findsOneWidget,
      );
    },
  );
}
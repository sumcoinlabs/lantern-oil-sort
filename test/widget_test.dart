import 'package:flutter_test/flutter_test.dart';
import 'package:lantern_oil_sort/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen opens level one', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LanternOilSortApp());
    await tester.pumpAndSettle();

    expect(find.text('Lantern Oil Sort'), findsOneWidget);
    await tester.tap(find.text('Open level one'));
    await tester.pumpAndSettle();
    expect(find.text('Level one'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });
}

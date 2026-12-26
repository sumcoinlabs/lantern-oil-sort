import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lantern_oil_sort/main.dart';
import 'package:lantern_oil_sort/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start screen opens level one', (tester) async {
    SharedPreferences.setMockInitialValues({'lantern.ageGateAnswered': true});
    await tester.pumpWidget(const LanternOilSortApp());
    await tester.pumpAndSettle();

    expect(find.text('Lantern Oil Sort'), findsOneWidget);
    await tester.tap(find.text('Open level one'));
    await tester.pumpAndSettle();
    expect(find.text('Level one'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets(
    'age gate shows a pre-checked 16+ box and continues when unchecked',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const LanternOilSortApp());
      await tester.pumpAndSettle();

      expect(find.text('I am 16 or older'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Lantern Oil Sort'), findsNothing);
      final box = tester.widget<CheckboxListTile>(
        find.byKey(const Key('age-16-checkbox')),
      );
      expect(box.value, isTrue);

      await tester.tap(find.byKey(const Key('age-16-checkbox')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('age-16-checkbox')))
            .value,
        isFalse,
      );

      await tester.tap(find.byKey(const Key('age-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Lantern Oil Sort'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('lantern.ageGateAnswered'), isTrue);
      expect(prefs.getBool('lantern.age16OrOlder'), isFalse);
      expect(await LanternProgressStore().isSixteenOrOlder(), isFalse);
    },
  );

  testWidgets('age gate records 16 or older when the box stays checked', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LanternOilSortApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('age-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Lantern Oil Sort'), findsOneWidget);
    expect(await LanternProgressStore().isSixteenOrOlder(), isTrue);
  });
}

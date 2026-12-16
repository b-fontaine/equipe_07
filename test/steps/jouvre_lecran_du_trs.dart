// Étape « j'ouvre l'écran du TRS » : ouvre l'application et navigue vers TRS.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';

Future<void> jouvreLecranDuTrs(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
  await tester.tap(find.text('TRS'));
  await tester.pumpAndSettle();
}

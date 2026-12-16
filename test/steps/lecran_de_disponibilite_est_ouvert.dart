// Étape « l'écran de disponibilité est ouvert » : ouvre l'application et navigue vers Disponibilité.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';

Future<void> lecranDeDisponibiliteEstOuvert(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Disponibilité'));
  await tester.pumpAndSettle();
}

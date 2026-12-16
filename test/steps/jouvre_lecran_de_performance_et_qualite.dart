// Étape « j'ouvre l'écran de performance et qualité » : ouvre l'app et navigue vers cet écran.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';

/// Usage: j'ouvre l'écran de performance et qualité
Future<void> jouvreLecranDePerformanceEtQualite(WidgetTester tester) async {
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Performance & Qualité'));
  await tester.pumpAndSettle();
}

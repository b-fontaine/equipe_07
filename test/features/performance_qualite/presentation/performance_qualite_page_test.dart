// Tests d'écran de PerformanceQualitePage : refus par rôle, bascule vers Responsable et accessibilité.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/usecases/initialiser_quarts_exemple.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/usecases/initialiser_performance_exemple.dart';

void main() {
  Future<void> verifierLesReglesDAccessibilite(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets(
    'l’opérateur est refusé puis le responsable voit performance et qualité',
    (tester) async {
      await sl.reset();
      configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
      addTearDown(sl.reset);
      await sl<InitialiserQuartsExemple>()();
      await sl<InitialiserPerformanceExemple>()();

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Performance & Qualité'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Accès refusé : action réservée au rôle Responsable.',
        ),
        findsOneWidget,
      );
      await verifierLesReglesDAccessibilite(tester);

      await tester.tap(find.text('Responsable'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Poste 1'));
      await tester.pumpAndSettle();

      expect(find.text('Performance : 90,0 %'), findsOneWidget);
      expect(find.text('Qualité : 97,4 %'), findsOneWidget);
      expect(find.text('Plafond performance : non'), findsOneWidget);
      await verifierLesReglesDAccessibilite(tester);

      await tester.tap(find.textContaining('Poste 2'));
      await tester.pumpAndSettle();

      expect(find.text('Performance : 100,0 %'), findsOneWidget);
      expect(find.text('Qualité : 98,0 %'), findsOneWidget);
      expect(
        find.text('Plafond performance : oui (plafonnée à 100 %)'),
        findsOneWidget,
      );
    },
  );
}

// Tests unitaires de la règle métier calculerTrs (règle 1 UTC / 540 min + règle 6 décomposition et cas dégénérés).
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/declaration_production.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/calculer_trs.dart';

void main() {
  group('calculerTrs', () {
    test('quart de nuit du 24 au 25 octobre 2026 (20:00-05:00 UTC) dure 540 min et calcule le TRS', () {
      final quartNuit = Quart(
        id: 1,
        poste: 'Poste 1',
        debutUtc: DateTime.utc(2026, 10, 24, 20, 0),
        finUtc: DateTime.utc(2026, 10, 25, 5, 0),
      );
      final declarations = [
        DeclarationProduction(
          id: 1,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-2026-001',
          tempsCycleIdealSecondes: 50,
          piecesProduites: 540,
          piecesRebutees: 0,
          declareeLeUtc: DateTime.utc(2026, 10, 25, 4, 30),
        ),
      ];

      final resultat = calculerTrs(
        quart: quartNuit,
        arrets: const [],
        declarations: declarations,
      );

      expect(resultat.disponibilite.tempsOuvertureMinutes, 540);
      expect(resultat.disponibilite.disponibiliteFormatee, '100,0 %');
      expect(resultat.performanceQualite.performanceFormatee, '83,3 %');
      expect(resultat.performanceQualite.qualiteFormatee, '100,0 %');
      expect(resultat.trsFormate, '83,3 %');
    });

    test(
      'calcul complet avec pertes de disponibilité, performance et qualité',
      () {
        final debut = DateTime.utc(2026, 10, 6, 4, 0);
        final quart = Quart(
          id: 2,
          poste: 'Poste 2',
          debutUtc: debut,
          finUtc: debut.add(const Duration(minutes: 480)),
        );
        final arrets = [
          Arret(
            id: 1,
            quartId: 2,
            type: TypeArret.panne,
            debutUtc: debut.add(const Duration(minutes: 60)),
            finUtc: debut.add(const Duration(minutes: 108)),
          ),
        ];
        // Disponibilité : 432 / 480 = 90,0 %
        // Performance : (380 * 60 / 60) / 432 = 380 / 432 = 87,9629 %
        // Qualité : 342 / 380 = 90,0 %
        // TRS : 0.9 * (380/432) * 0.9 = 71,25 % -> 71,3 %
        final declarations = [
          DeclarationProduction(
            id: 2,
            quartId: 2,
            ordreFabricationId: 2,
            ordreReference: 'OF-2026-002',
            tempsCycleIdealSecondes: 60,
            piecesProduites: 380,
            piecesRebutees: 38,
            declareeLeUtc: debut.add(const Duration(minutes: 450)),
          ),
        ];

        final resultat = calculerTrs(
          quart: quart,
          arrets: arrets,
          declarations: declarations,
        );

        expect(resultat.disponibilite.disponibiliteFormatee, '90,0 %');
        expect(resultat.performanceQualite.performanceFormatee, '88,0 %');
        expect(resultat.performanceQualite.qualiteFormatee, '90,0 %');
        expect(resultat.trsFormate, '71,3 %');
      },
    );

    test('quart sans déclaration donne TRS Non calculable sans erreur', () {
      final debut = DateTime.utc(2026, 10, 6, 4, 0);
      final quart = Quart(
        id: 3,
        poste: 'Poste 3',
        debutUtc: debut,
        finUtc: debut.add(const Duration(minutes: 480)),
      );

      final resultat = calculerTrs(
        quart: quart,
        arrets: const [],
        declarations: const [],
      );

      expect(resultat.disponibilite.disponibiliteFormatee, '100,0 %');
      expect(resultat.performanceQualite.qualitePourcent, isNull);
      expect(resultat.trsPourcent, isNull);
      expect(resultat.trsFormate, 'Non calculable');
    });

    test('temps de marche nul donne TRS Non calculable sans erreur', () {
      final debut = DateTime.utc(2026, 10, 6, 4, 0);
      final quart = Quart(
        id: 4,
        poste: 'Poste 4',
        debutUtc: debut,
        finUtc: debut.add(const Duration(minutes: 60)),
      );
      final arrets = [
        Arret(
          id: 2,
          quartId: 4,
          type: TypeArret.pause,
          debutUtc: debut,
          finUtc: debut.add(const Duration(minutes: 60)),
        ),
      ];

      final resultat = calculerTrs(
        quart: quart,
        arrets: arrets,
        declarations: const [],
      );

      expect(resultat.disponibilite.disponibilitePourcent, isNull);
      expect(resultat.trsPourcent, isNull);
      expect(resultat.trsFormate, 'Non calculable');
    });
  });
}

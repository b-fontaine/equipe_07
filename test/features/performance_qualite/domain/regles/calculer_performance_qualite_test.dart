// Tests unitaires des règles pures de performance et qualité (règles 4 et 5).
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/declaration_production.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/regles/calculer_performance_qualite.dart';

void main() {
  final horodatage = DateTime.utc(2026, 10, 6, 12, 0);

  test('calcule la performance et la qualité sur une déclaration nominale', () {
    final resultat = calculerPerformanceQualite(
      tempsMarcheMinutes: 390,
      declarations: [
        DeclarationProduction(
          id: 1,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-2026-001',
          tempsCycleIdealSecondes: 30,
          piecesProduites: 702,
          piecesRebutees: 18,
          declareeLeUtc: horodatage,
        ),
      ],
    );

    expect(resultat.totalPiecesProduites, 702);
    expect(resultat.totalPiecesRebutees, 18);
    expect(resultat.totalPiecesBonnes, 684);
    expect(resultat.tempsUtileTheoriqueMinutes, closeTo(351.0, 1e-9));
    expect(resultat.performancePourcent, closeTo(90.0, 1e-9));
    expect(resultat.performancePlafonnee, isFalse);
    expect(resultat.performanceFormatee, '90,0 %');
    expect(resultat.qualitePourcent, closeTo((684 / 702) * 100, 1e-9));
    expect(resultat.qualiteFormatee, '97,4 %');
  });

  test('plafonne la performance à 100 % et active performance_plafonnee', () {
    final resultat = calculerPerformanceQualite(
      tempsMarcheMinutes: 390,
      declarations: [
        DeclarationProduction(
          id: 2,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-2026-001',
          tempsCycleIdealSecondes: 30,
          piecesProduites: 800,
          piecesRebutees: 0,
          declareeLeUtc: horodatage,
        ),
      ],
    );

    expect(resultat.performancePourcent, 100.0);
    expect(resultat.performancePlafonnee, isTrue);
    expect(resultat.performanceFormatee, '100,0 %');
    expect(resultat.qualitePourcent, 100.0);
    expect(resultat.qualiteFormatee, '100,0 %');
  });

  test('une performance exactement égale à 100 % n’active pas le plafond', () {
    final resultat = calculerPerformanceQualite(
      tempsMarcheMinutes: 390,
      declarations: [
        DeclarationProduction(
          id: 3,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-2026-001',
          tempsCycleIdealSecondes: 30,
          piecesProduites: 780,
          piecesRebutees: 0,
          declareeLeUtc: horodatage,
        ),
      ],
    );

    expect(resultat.performancePourcent, 100.0);
    expect(resultat.performancePlafonnee, isFalse);
  });

  test(
    'agrège plusieurs déclarations sur différents OF dans un même quart',
    () {
      final resultat = calculerPerformanceQualite(
        tempsMarcheMinutes: 400,
        declarations: [
          DeclarationProduction(
            id: 4,
            quartId: 1,
            ordreFabricationId: 1,
            ordreReference: 'OF-1',
            tempsCycleIdealSecondes: 30,
            piecesProduites: 400,
            piecesRebutees: 10,
            declareeLeUtc: horodatage,
          ),
          DeclarationProduction(
            id: 5,
            quartId: 1,
            ordreFabricationId: 2,
            ordreReference: 'OF-2',
            tempsCycleIdealSecondes: 60,
            piecesProduites: 120,
            piecesRebutees: 3,
            declareeLeUtc: horodatage,
          ),
        ],
      );

      // Temps théorique : (400 * 30s + 120 * 60s) / 60 = 200 + 120 = 320 min -> 320 / 400 = 80,0 %.
      // Qualité : (520 - 13) / 520 = 507 / 520 = 97,5 %.
      expect(resultat.tempsUtileTheoriqueMinutes, closeTo(320.0, 1e-9));
      expect(resultat.performancePourcent, closeTo(80.0, 1e-9));
      expect(resultat.performancePlafonnee, isFalse);
      expect(resultat.qualitePourcent, closeTo(97.5, 1e-9));
      expect(resultat.qualiteFormatee, '97,5 %');
    },
  );

  test('cas dégénérés : temps de marche nul ou aucune pièce produite', () {
    final sansTempsMarche = calculerPerformanceQualite(
      tempsMarcheMinutes: 0,
      declarations: [
        DeclarationProduction(
          id: 6,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-1',
          tempsCycleIdealSecondes: 30,
          piecesProduites: 10,
          piecesRebutees: 0,
          declareeLeUtc: horodatage,
        ),
      ],
    );

    expect(sansTempsMarche.performancePourcent, isNull);
    expect(sansTempsMarche.performancePlafonnee, isFalse);
    expect(sansTempsMarche.performanceFormatee, 'Non calculable');
    expect(sansTempsMarche.qualitePourcent, 100.0);

    final sansPieces = calculerPerformanceQualite(
      tempsMarcheMinutes: 480,
      declarations: const [],
    );

    expect(sansPieces.performancePourcent, 0.0);
    expect(sansPieces.performanceFormatee, '0,0 %');
    expect(sansPieces.qualitePourcent, isNull);
    expect(sansPieces.qualiteFormatee, 'Non calculable');
  });
}

// Étape BDD : crée une base en mémoire avec un quart, son temps de marche et une déclaration.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/repositories/performance_qualite_repository.dart';

/// Usage: un quart de {480} minutes de marche avec {0} pièces produites dont {0} rebutées à {30} secondes par pièce
Future<void>
unQuartDeMinutesDeMarcheAvecPiecesProduitesDontRebuteesASecondesParPiece(
  WidgetTester tester,
  num tempsMarcheMinutes,
  num piecesProduites,
  num piecesRebutees,
  num tempsCycleSecondes,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);
  sl<UtilisateurCourantSimule>().role = Role.responsable;

  final dispoRepo = sl<DisponibiliteRepository>();
  final perfRepo = sl<PerformanceQualiteRepository>();

  final debut = DateTime.utc(2026, 10, 6, 4, 0);
  const dureeQuartMinutes = 480;
  final quartId = await dispoRepo.creerQuart(
    poste: 'Poste 1',
    debutUtc: debut,
    finUtc: debut.add(const Duration(minutes: dureeQuartMinutes)),
  );

  final pauseMinutes = dureeQuartMinutes - tempsMarcheMinutes.toInt();
  if (pauseMinutes > 0) {
    await dispoRepo.ajouterArret(
      quartId: quartId,
      type: TypeArret.pause,
      debutUtc: debut.add(const Duration(minutes: 120)),
      finUtc: debut.add(Duration(minutes: 120 + pauseMinutes)),
    );
  }

  final ofId = await perfRepo.creerOrdreFabrication(
    reference: 'OF-2026-001',
    tempsCycleIdealSecondes: tempsCycleSecondes.toDouble(),
  );

  if (piecesProduites > 0) {
    await perfRepo.enregistrerDeclaration(
      quartId: quartId,
      ordreFabricationId: ofId,
      piecesProduites: piecesProduites.toInt(),
      piecesRebutees: piecesRebutees.toInt(),
      declareeLeUtc: debut.add(const Duration(minutes: dureeQuartMinutes)),
    );
  }
}

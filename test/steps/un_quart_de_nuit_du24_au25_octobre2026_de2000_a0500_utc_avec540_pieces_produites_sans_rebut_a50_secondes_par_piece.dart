// Étape BDD : quart de nuit du 24 au 25 octobre 2026 (20:00-05:00 UTC = 540 min) avec 540 pièces à 50 s/pièce.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/repositories/performance_qualite_repository.dart';

Future<void>
unQuartDeNuitDu24Au25Octobre2026De2000A0500UtcAvec540PiecesProduitesSansRebutA50SecondesParPiece(
  WidgetTester tester,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);

  final dispoRepo = sl<DisponibiliteRepository>();
  final perfRepo = sl<PerformanceQualiteRepository>();

  final quartId = await dispoRepo.creerQuart(
    poste: 'Poste 1',
    debutUtc: DateTime.utc(2026, 10, 24, 20, 0),
    finUtc: DateTime.utc(2026, 10, 25, 5, 0),
  );
  final ofId = await perfRepo.creerOrdreFabrication(
    reference: 'OF-2026-NUIT',
    tempsCycleIdealSecondes: 50,
  );
  await perfRepo.enregistrerDeclaration(
    quartId: quartId,
    ordreFabricationId: ofId,
    piecesProduites: 540,
    piecesRebutees: 0,
    declareeLeUtc: DateTime.utc(2026, 10, 25, 4, 30),
  );
}

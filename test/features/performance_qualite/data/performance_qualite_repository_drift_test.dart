// Tests d'intégration du PerformanceQualiteRepositoryDrift sur base SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/disponibilite/data/disponibilite_repository_drift.dart';
import 'package:projet_fil_rouge/features/performance_qualite/data/performance_qualite_repository_drift.dart';

void main() {
  late BaseDeDonnees base;
  late DisponibiliteRepositoryDrift dispoRepo;
  late PerformanceQualiteRepositoryDrift perfRepo;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    dispoRepo = DisponibiliteRepositoryDrift(base);
    perfRepo = PerformanceQualiteRepositoryDrift(base);
  });

  tearDown(() => base.close());

  test(
    'enregistre un OF et une déclaration et les relit avec jointure',
    () async {
      final quartId = await dispoRepo.creerQuart(
        poste: 'Poste 1',
        debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
        finUtc: DateTime.utc(2026, 10, 6, 12, 0),
      );
      final ofId = await perfRepo.creerOrdreFabrication(
        reference: 'OF-2026-001',
        tempsCycleIdealSecondes: 30,
      );
      await perfRepo.enregistrerDeclaration(
        quartId: quartId,
        ordreFabricationId: ofId,
        piecesProduites: 702,
        piecesRebutees: 18,
        declareeLeUtc: DateTime.utc(2026, 10, 6, 12, 0),
      );

      final ofs = await perfRepo.listerOrdresFabrication();
      final declarations = await perfRepo.listerDeclarationsPourQuart(quartId);

      expect(ofs, hasLength(1));
      expect(ofs.first.reference, 'OF-2026-001');
      expect(declarations, hasLength(1));
      expect(declarations.first.ordreReference, 'OF-2026-001');
      expect(declarations.first.tempsCycleIdealSecondes, 30);
      expect(declarations.first.piecesProduites, 702);
      expect(declarations.first.piecesRebutees, 18);
      expect(declarations.first.declareeLeUtc.isUtc, isTrue);
    },
  );
}

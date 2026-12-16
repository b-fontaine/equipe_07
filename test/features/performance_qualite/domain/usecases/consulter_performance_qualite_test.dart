// Tests unitaires du cas d'usage ConsulterPerformanceQualite et de la garde RequireRole.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/declaration_production.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/repositories/performance_qualite_repository.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/usecases/consulter_performance_qualite.dart';

class _MockDisponibiliteRepository extends Mock
    implements DisponibiliteRepository {}

class _MockPerformanceQualiteRepository extends Mock
    implements PerformanceQualiteRepository {}

void main() {
  late _MockDisponibiliteRepository dispoRepo;
  late _MockPerformanceQualiteRepository perfRepo;

  final quart = Quart(
    id: 1,
    poste: 'Poste 1',
    debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
    finUtc: DateTime.utc(2026, 10, 6, 12, 0),
  );

  setUp(() {
    dispoRepo = _MockDisponibiliteRepository();
    perfRepo = _MockPerformanceQualiteRepository();
    when(() => dispoRepo.lireQuart(1)).thenAnswer((_) async => quart);
    when(() => dispoRepo.listerArretsPourQuart(1)).thenAnswer(
      (_) async => [
        Arret(
          id: 1,
          quartId: 1,
          type: TypeArret.pause,
          debutUtc: DateTime.utc(2026, 10, 6, 6, 0),
          finUtc: DateTime.utc(2026, 10, 6, 7, 30),
        ),
      ],
    );
    when(() => perfRepo.listerDeclarationsPourQuart(1)).thenAnswer(
      (_) async => [
        DeclarationProduction(
          id: 1,
          quartId: 1,
          ordreFabricationId: 1,
          ordreReference: 'OF-2026-001',
          tempsCycleIdealSecondes: 30,
          piecesProduites: 702,
          piecesRebutees: 18,
          declareeLeUtc: DateTime.utc(2026, 10, 6, 12, 0),
        ),
      ],
    );
  });

  test(
    'refuse à un opérateur de consulter la performance et la qualité',
    () async {
      final usecase = ConsulterPerformanceQualite(
        dispoRepo,
        perfRepo,
        UtilisateurCourantSimule(role: Role.operateur),
      );

      await expectLater(usecase(1), throwsA(isA<AccesRefuse>()));
      verifyNever(() => perfRepo.listerDeclarationsPourQuart(any()));
    },
  );

  test('calcule la performance et la qualité pour un responsable', () async {
    final usecase = ConsulterPerformanceQualite(
      dispoRepo,
      perfRepo,
      UtilisateurCourantSimule(role: Role.responsable),
    );

    final resultat = await usecase(1);

    expect(resultat.tempsMarcheMinutes, 390);
    expect(resultat.performanceFormatee, '90,0 %');
    expect(resultat.qualiteFormatee, '97,4 %');
    expect(resultat.performancePlafonnee, isFalse);
  });
}

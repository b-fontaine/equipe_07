// Tests du Cubit PerformanceQualiteCubit avec blocTest et mocktail.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/usecases/lister_quarts.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/declaration_production.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/resultat_performance_qualite.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/repositories/performance_qualite_repository.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/usecases/consulter_performance_qualite.dart';
import 'package:projet_fil_rouge/features/performance_qualite/presentation/performance_qualite_cubit.dart';
import 'package:projet_fil_rouge/features/performance_qualite/presentation/performance_qualite_state.dart';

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

  final declaration = DeclarationProduction(
    id: 1,
    quartId: 1,
    ordreFabricationId: 1,
    ordreReference: 'OF-2026-001',
    tempsCycleIdealSecondes: 30,
    piecesProduites: 960,
    piecesRebutees: 0,
    declareeLeUtc: DateTime.utc(2026, 10, 6, 12, 0),
  );

  setUp(() {
    dispoRepo = _MockDisponibiliteRepository();
    perfRepo = _MockPerformanceQualiteRepository();
    when(() => dispoRepo.listerQuarts()).thenAnswer((_) async => [quart]);
    when(() => dispoRepo.lireQuart(1)).thenAnswer((_) async => quart);
    when(() => dispoRepo.listerArretsPourQuart(1)).thenAnswer((_) async => []);
    when(() => perfRepo.listerDeclarationsPourQuart(1))
        .thenAnswer((_) async => [declaration]);
  });

  PerformanceQualiteCubit construire(Role role) => PerformanceQualiteCubit(
    listerQuarts: ListerQuarts(dispoRepo),
    consulterPerformanceQualite: ConsulterPerformanceQualite(
      dispoRepo,
      perfRepo,
      UtilisateurCourantSimule(role: role),
    ),
  );

  blocTest<PerformanceQualiteCubit, PerformanceQualiteState>(
    'charger affiche le bilan de performance et qualité pour le responsable',
    build: () => construire(Role.responsable),
    act: (cubit) => cubit.charger(),
    expect: () => [
      PerformanceQualitePret(
        quarts: [quart],
        quartSelectionne: quart,
        declarations: [declaration],
        resultat: const ResultatPerformanceQualite(
          tempsMarcheMinutes: 480,
          totalPiecesProduites: 960,
          totalPiecesRebutees: 0,
          tempsUtileTheoriqueMinutes: 480.0,
          performancePourcent: 100.0,
          performancePlafonnee: false,
          qualitePourcent: 100.0,
        ),
      ),
    ],
  );

  blocTest<PerformanceQualiteCubit, PerformanceQualiteState>(
    'charger émet un refus d’accès pour l’opérateur',
    build: () => construire(Role.operateur),
    act: (cubit) => cubit.charger(),
    expect: () => [isA<PerformanceQualiteRefusee>()],
  );
}

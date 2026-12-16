// Tests du Cubit TrsCubit avec blocTest et mocktail.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/resultat_disponibilite.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/usecases/lister_quarts.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/declaration_production.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/entities/resultat_performance_qualite.dart';
import 'package:projet_fil_rouge/features/performance_qualite/domain/repositories/performance_qualite_repository.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/resultat_trs.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/consulter_trs.dart';
import 'package:projet_fil_rouge/features/trs/presentation/trs_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/trs_state.dart';

class MockDisponibiliteRepository extends Mock
    implements DisponibiliteRepository {}

class MockPerformanceQualiteRepository extends Mock
    implements PerformanceQualiteRepository {}

void main() {
  late MockDisponibiliteRepository dispRepo;
  late MockPerformanceQualiteRepository pqRepo;

  final quartNuit = Quart(
    id: 1,
    poste: 'Poste 1',
    debutUtc: DateTime.utc(2026, 10, 24, 20, 0),
    finUtc: DateTime.utc(2026, 10, 25, 5, 0),
  );

  setUp(() {
    dispRepo = MockDisponibiliteRepository();
    pqRepo = MockPerformanceQualiteRepository();
  });

  blocTest<TrsCubit, TrsState>(
    'charger émet TrsPret avec le TRS du premier quart',
    build: () {
      when(() => dispRepo.listerQuarts()).thenAnswer((_) async => [quartNuit]);
      when(() => dispRepo.lireQuart(1)).thenAnswer((_) async => quartNuit);
      when(() => dispRepo.listerArretsPourQuart(1)).thenAnswer((_) async => []);
      when(() => pqRepo.listerDeclarationsPourQuart(1)).thenAnswer(
        (_) async => [
          DeclarationProduction(
            id: 1,
            quartId: 1,
            ordreFabricationId: 1,
            ordreReference: 'OF-1',
            tempsCycleIdealSecondes: 60,
            piecesProduites: 540,
            piecesRebutees: 0,
            declareeLeUtc: DateTime.utc(2026, 10, 25, 4, 30),
          ),
        ],
      );
      return TrsCubit(
        listerQuarts: ListerQuarts(dispRepo),
        consulterTrs: ConsulterTrs(dispRepo, pqRepo),
      );
    },
    act: (cubit) => cubit.charger(),
    expect: () => [
      TrsPret(
        quarts: [quartNuit],
        quartSelectionne: quartNuit,
        resultat: ResultatTrs(
          quart: quartNuit,
          disponibilite: const ResultatDisponibilite(
            tempsOuvertureMinutes: 540,
            tempsRequisMinutes: 540,
            tempsMarcheMinutes: 540,
            disponibilitePourcent: 100.0,
          ),
          performanceQualite: const ResultatPerformanceQualite(
            tempsMarcheMinutes: 540,
            totalPiecesProduites: 540,
            totalPiecesRebutees: 0,
            tempsUtileTheoriqueMinutes: 540.0,
            performancePourcent: 100.0,
            performancePlafonnee: false,
            qualitePourcent: 100.0,
          ),
          trsPourcent: 100.0,
        ),
      ),
    ],
  );

  blocTest<TrsCubit, TrsState>(
    'charger émet TrsPret vide quand il n’y a aucun quart',
    build: () {
      when(() => dispRepo.listerQuarts()).thenAnswer((_) async => []);
      return TrsCubit(
        listerQuarts: ListerQuarts(dispRepo),
        consulterTrs: ConsulterTrs(dispRepo, pqRepo),
      );
    },
    act: (cubit) => cubit.charger(),
    expect: () => [const TrsPret(quarts: [])],
  );
}

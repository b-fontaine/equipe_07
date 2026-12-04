// Tests du Cubit DisponibiliteCubit avec blocTest et mocktail.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/resultat_disponibilite.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/usecases/consulter_disponibilite.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/usecases/lister_quarts.dart';
import 'package:projet_fil_rouge/features/disponibilite/presentation/disponibilite_cubit.dart';
import 'package:projet_fil_rouge/features/disponibilite/presentation/disponibilite_state.dart';

class MockDisponibiliteRepository extends Mock
    implements DisponibiliteRepository {}

void main() {
  late MockDisponibiliteRepository repository;

  final quart = Quart(
    id: 1,
    poste: 'Poste 1',
    debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
    finUtc: DateTime.utc(2026, 10, 6, 12, 0),
  );

  setUp(() {
    repository = MockDisponibiliteRepository();
  });

  blocTest<DisponibiliteCubit, DisponibiliteState>(
    'charger émet DisponibilitePret avec le résultat du premier quart',
    build: () {
      when(() => repository.listerQuarts()).thenAnswer((_) async => [quart]);
      when(() => repository.lireQuart(1)).thenAnswer((_) async => quart);
      when(() => repository.listerArretsPourQuart(1)).thenAnswer(
        (_) async => [
          Arret(
            id: 1,
            quartId: 1,
            type: TypeArret.pause,
            debutUtc: DateTime.utc(2026, 10, 6, 6, 0),
            finUtc: DateTime.utc(2026, 10, 6, 6, 30),
          ),
        ],
      );
      return DisponibiliteCubit(
        listerQuarts: ListerQuarts(repository),
        consulterDisponibilite: ConsulterDisponibilite(repository),
      );
    },
    act: (cubit) => cubit.charger(),
    expect: () => [
      DisponibilitePret(
        quarts: [quart],
        quartSelectionne: quart,
        resultat: const ResultatDisponibilite(
          tempsOuvertureMinutes: 480,
          tempsRequisMinutes: 450,
          tempsMarcheMinutes: 450,
          disponibilitePourcent: 100.0,
        ),
      ),
    ],
  );

  blocTest<DisponibiliteCubit, DisponibiliteState>(
    'charger émet DisponibilitePret vide quand il n’y a aucun quart',
    build: () {
      when(() => repository.listerQuarts()).thenAnswer((_) async => []);
      return DisponibiliteCubit(
        listerQuarts: ListerQuarts(repository),
        consulterDisponibilite: ConsulterDisponibilite(repository),
      );
    },
    act: (cubit) => cubit.charger(),
    expect: () => [const DisponibilitePret(quarts: [])],
  );
}

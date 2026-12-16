// Étape BDD : crée une base en mémoire avec un quart de 480 min, pause 30, panne 45, changement de série 15.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';

Future<void>
unQuartDe480MinutesAvecUnePauseDe30MinutesUnePanneDe45MinutesEtUnChangementDeSerieDe15Minutes(
  WidgetTester tester,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);

  final repo = sl<DisponibiliteRepository>();
  final debut = DateTime.utc(2026, 10, 6, 4, 0);
  final quartId = await repo.creerQuart(
    poste: 'Poste 1',
    debutUtc: debut,
    finUtc: debut.add(const Duration(minutes: 480)),
  );
  await repo.ajouterArret(
    quartId: quartId,
    type: TypeArret.pause,
    debutUtc: debut.add(const Duration(minutes: 120)),
    finUtc: debut.add(const Duration(minutes: 150)),
  );
  await repo.ajouterArret(
    quartId: quartId,
    type: TypeArret.panne,
    debutUtc: debut.add(const Duration(minutes: 200)),
    finUtc: debut.add(const Duration(minutes: 245)),
  );
  await repo.ajouterArret(
    quartId: quartId,
    type: TypeArret.changementSerie,
    debutUtc: debut.add(const Duration(minutes: 300)),
    finUtc: debut.add(const Duration(minutes: 315)),
  );
}

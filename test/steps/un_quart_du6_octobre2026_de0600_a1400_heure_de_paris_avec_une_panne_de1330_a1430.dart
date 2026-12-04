// Étape BDD : quart du 6 octobre 2026 (06:00-14:00 Paris = 04:00-12:00 UTC) avec panne 13:30-14:30 Paris (11:30-12:30 UTC).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';

Future<void>
unQuartDu6Octobre2026De0600A1400HeureDeParisAvecUnePanneDe1330A1430(
  WidgetTester tester,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);

  final repo = sl<DisponibiliteRepository>();
  final quartId = await repo.creerQuart(
    poste: 'Poste 1',
    debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
    finUtc: DateTime.utc(2026, 10, 6, 12, 0),
  );
  await repo.ajouterArret(
    quartId: quartId,
    type: TypeArret.panne,
    debutUtc: DateTime.utc(2026, 10, 6, 11, 30),
    finUtc: DateTime.utc(2026, 10, 6, 12, 30),
  );
}

// Étape BDD : crée une base en mémoire avec un quart de 480 min sans arrêt ni déclaration.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/repositories/disponibilite_repository.dart';

Future<void> unQuartDe480MinutesSansAucunArretNiDeclaration(
  WidgetTester tester,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);

  final debut = DateTime.utc(2026, 10, 6, 4, 0);
  await sl<DisponibiliteRepository>().creerQuart(
    poste: 'Poste 1',
    debutUtc: debut,
    finUtc: debut.add(const Duration(minutes: 480)),
  );
}

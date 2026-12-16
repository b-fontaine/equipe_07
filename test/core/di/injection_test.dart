// Test de l'annuaire get_it : vérifie que le seed du démarrage est enregistré.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/production/domain/usecases/generer_jeu_demonstration.dart';

void main() {
  tearDown(() async {
    await sl.reset();
  });

  test('configurerDependances enregistre GenererJeuDemonstration', () async {
    await sl.reset();
    final base = BaseDeDonnees(NativeDatabase.memory());
    configurerDependances(base: base);

    final generer = sl<GenererJeuDemonstration>();
    await generer();

    final quarts = await base.select(base.quarts).get();
    expect(quarts, hasLength(6 * 90));
  });
}

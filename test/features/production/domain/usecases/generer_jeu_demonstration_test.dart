// Tests du jeu de démonstration (Story S4) sur base SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/production/data/seed_repository_drift.dart';
import 'package:projet_fil_rouge/features/production/domain/usecases/generer_jeu_demonstration.dart';

void main() {
  late BaseDeDonnees base;
  late GenererJeuDemonstration generer;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    generer = GenererJeuDemonstration(SeedRepositoryDrift(base));
  });

  tearDown(() => base.close());

  test('génère 6 postes, 90 quarts/poste (~3 000 déclarations et arrêts) et le quart de nuit du 24->25 oct 2026', () async {
    await generer();

    final postes = await base.select(base.postes).get();
    final quarts = await base.select(base.quarts).get();
    final arrets = await base.select(base.arrets).get();
    final declarations = await base.select(base.declarations).get();

    expect(postes, hasLength(6));
    expect(quarts, hasLength(6 * 90));
    expect(arrets.length + declarations.length, inInclusiveRange(2700, 3300));

    final quartNuit = quarts.where(
      (q) =>
          q.debutUtc.toUtc() == DateTime.utc(2026, 10, 24, 20, 0) &&
          q.finUtc.toUtc() == DateTime.utc(2026, 10, 25, 5, 0),
    );
    expect(quartNuit, hasLength(6));

    // Idempotence : un deuxième appel ne duplique rien.
    await generer();
    expect(await base.select(base.quarts).get(), hasLength(6 * 90));
  });
}

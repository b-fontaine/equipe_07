// Test d'intégrité de la base sur une base SQLite en mémoire : schéma, clés étrangères, contraintes.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';

void main() {
  late BaseDeDonnees base;

  setUp(() => base = BaseDeDonnees(NativeDatabase.memory()));
  tearDown(() => base.close());

  test('chaque table déclarée existe dans la base créée', () async {
    final lignes = await base
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    expect(
      lignes.map((l) => l.read<String>('name')),
      unorderedEquals(base.allTables.map((t) => t.actualTableName)),
    );
  });

  test('les clés étrangères sont activées', () async {
    final ligne = await base.customSelect('PRAGMA foreign_keys').getSingle();
    expect(ligne.read<int>('foreign_keys'), 1);
  });

  test('SQLite ne signale aucun défaut d’intégrité', () async {
    final integrite = await base
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    final cles = await base.customSelect('PRAGMA foreign_key_check').get();

    expect(integrite.read<String>('integrity_check'), 'ok');
    expect(cles, isEmpty);
  });

  test('la table jets a les colonnes attendues, en ASCII snake_case', () async {
    final colonnes = await base.customSelect('PRAGMA table_info(jets)').get();

    expect(colonnes.map((c) => c.read<String>('name')), [
      'id',
      'valeur',
      'dd',
      'reussi',
      'lance_le',
    ]);
  });

  test('la base refuse un jet de valeur 0', () async {
    final insertion = base
        .into(base.jets)
        .insert(
          JetsCompanion.insert(
            valeur: 0,
            dd: 10,
            reussi: false,
            lanceLe: DateTime.utc(2026, 12, 2),
          ),
        );

    await expectLater(insertion, throwsA(isA<SqliteException>()));
  });

  test('les tables quarts et arrets ont les colonnes attendues', () async {
    final colsQuarts = await base
        .customSelect('PRAGMA table_info(quarts)')
        .get();
    final colsArrets = await base
        .customSelect('PRAGMA table_info(arrets)')
        .get();

    expect(colsQuarts.map((c) => c.read<String>('name')), [
      'id',
      'poste',
      'debut_utc',
      'fin_utc',
    ]);
    expect(colsArrets.map((c) => c.read<String>('name')), [
      'id',
      'quart_id',
      'type',
      'debut_utc',
      'fin_utc',
      'commentaire',
    ]);
  });

  test('la base refuse un arrêt lié à un quart inexistant', () async {
    final insertion = base
        .into(base.arrets)
        .insert(
          ArretsCompanion.insert(
            quartId: 999,
            type: 'panne',
            debutUtc: DateTime.utc(2026, 10, 6, 8, 0),
            finUtc: DateTime.utc(2026, 10, 6, 8, 30),
          ),
        );

    await expectLater(insertion, throwsA(isA<SqliteException>()));
  });

  test('les tables postes, ordres_fabrication et declarations ont les colonnes attendues', () async {
    final colsPostes = await base
        .customSelect('PRAGMA table_info(postes)')
        .get();
    final colsOf = await base
        .customSelect('PRAGMA table_info(ordres_fabrication)')
        .get();
    final colsDecl = await base
        .customSelect('PRAGMA table_info(declarations)')
        .get();

    expect(colsPostes.map((c) => c.read<String>('name')), [
      'id',
      'code',
      'libelle',
    ]);
    expect(colsOf.map((c) => c.read<String>('name')), [
      'id',
      'reference',
      'temps_cycle_ideal_secondes',
    ]);
    expect(colsDecl.map((c) => c.read<String>('name')), [
      'id',
      'quart_id',
      'ordre_fabrication_id',
      'pieces_produites',
      'pieces_rebutees',
      'declaree_le_utc',
    ]);
  });

  test('la base refuse un OF avec temps de cycle idéal <= 0', () async {
    final insertion = base
        .into(base.ordresFabrication)
        .insert(
          OrdresFabricationCompanion.insert(
            reference: 'OF-2026-001',
            tempsCycleIdealSecondes: 0,
          ),
        );

    await expectLater(insertion, throwsA(isA<SqliteException>()));
  });

  test('la base refuse des rebuts supérieurs aux pièces produites', () async {
    final quartId = await base
        .into(base.quarts)
        .insert(
          QuartsCompanion.insert(
            poste: 'Poste 1',
            debutUtc: DateTime.utc(2026, 10, 6, 4),
            finUtc: DateTime.utc(2026, 10, 6, 12),
          ),
        );
    final ofId = await base
        .into(base.ordresFabrication)
        .insert(
          OrdresFabricationCompanion.insert(
            reference: 'OF-2026-001',
            tempsCycleIdealSecondes: 30,
          ),
        );
    final insertion = base
        .into(base.declarations)
        .insert(
          DeclarationsCompanion.insert(
            quartId: quartId,
            ordreFabricationId: ofId,
            piecesProduites: 10,
            piecesRebutees: 11,
            declareeLeUtc: DateTime.utc(2026, 10, 6, 12),
          ),
        );

    await expectLater(insertion, throwsA(isA<SqliteException>()));
  });

  test(
    'la base refuse une déclaration liée à un quart ou OF inexistant',
    () async {
      final insertion = base
          .into(base.declarations)
          .insert(
            DeclarationsCompanion.insert(
              quartId: 999,
              ordreFabricationId: 999,
              piecesProduites: 10,
              piecesRebutees: 1,
              declareeLeUtc: DateTime.utc(2026, 10, 6, 10, 0),
            ),
          );

      await expectLater(insertion, throwsA(isA<SqliteException>()));
    },
  );
}

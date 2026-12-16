// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/performance_qualite/data/performance_qualite_repository_drift.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

import 'package:drift/native.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test(
    'la migration v3 conserve les données de production pour la performance',
    () async {
      final schema = await verifier.schemaAt(3);
      final ancienneBase = v3.DatabaseAtV3(schema.newConnection());
      await ancienneBase.customStatement(
        "INSERT INTO postes (id, code, libelle) VALUES (1, 'P1', 'Poste 1')",
        [],
      );
      await ancienneBase.customStatement(
        "INSERT INTO quarts (id, poste, debut_utc, fin_utc) VALUES (1, 'Poste 1', 1791266400, 1791295200)",
        [],
      );
      await ancienneBase.customStatement(
        "INSERT INTO ordres_fabrication (id, reference, temps_cycle_ideal_secondes) VALUES (1, 'OF-DEMO', 30)",
        [],
      );
      await ancienneBase.customStatement(
        'INSERT INTO declarations (id, quart_id, ordre_fabrication_id, pieces_produites, pieces_rebutees, declaree_le_utc) VALUES (1, 1, 1, 702, 18, 1791295200)',
        [],
      );
      await ancienneBase.close();
      final db = BaseDeDonnees(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 4);
      final declarations = await PerformanceQualiteRepositoryDrift(db)
          .listerDeclarationsPourQuart(1);
      expect(declarations, hasLength(1));
      expect(declarations.single.ordreReference, 'OF-DEMO');
      expect(declarations.single.piecesProduites, 702);
      expect(declarations.single.piecesRebutees, 18);
      expect((await db.select(db.postes).get()).single.code, 'P1');
      await expectLater(
        db.customStatement(
          'UPDATE declarations SET pieces_rebutees = 703 WHERE id = 1',
        ),
        throwsA(isA<SqliteException>()),
      );
    },
  );

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = BaseDeDonnees(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });
}

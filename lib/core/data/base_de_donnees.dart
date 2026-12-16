// Base SQLite de l'application (drift) : liste des tables, version du schéma et migrations.
import 'package:drift/drift.dart';

import '../../features/disponibilite/data/table_arrets.dart';
import '../../features/disponibilite/data/table_quarts.dart';
import '../../features/jets/data/table_jets.dart';
import '../../features/production/data/table_declarations.dart';
import '../../features/production/data/table_ordres_fabrication.dart';
import '../../features/production/data/table_postes.dart';
import 'base_de_donnees.steps.dart';
import 'connexion.dart';

part 'base_de_donnees.g.dart';

@DriftDatabase(
  tables: [Jets, Quarts, Arrets, Postes, OrdresFabrication, Declarations],
)
class BaseDeDonnees extends _$BaseDeDonnees {
  /// Ouvre la base persistante de l'application, ou celle fournie (base en mémoire des tests).
  BaseDeDonnees([QueryExecutor? executor])
    : super(executor ?? ouvrirConnexion());

  /// À augmenter de 1 à chaque changement du schéma (voir docs/ARCHITECTURE.md, section 7).
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.quarts);
        await m.createTable(schema.arrets);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.postes);
        await m.createTable(schema.ordresFabrication);
        await m.createTable(schema.declarations);
      },
      from3To4: (m, schema) async {
        await m.alterTable(TableMigration(schema.declarations));
      },
    ),
    beforeOpen: (details) async {
      // SQLite n'applique les clés étrangères que si on le lui demande, à chaque ouverture.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

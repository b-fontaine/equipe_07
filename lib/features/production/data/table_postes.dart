// Définition drift de la table `postes` : noms en ASCII snake_case.
import 'package:drift/drift.dart';

/// Une ligne de la table `postes`.
@DataClassName('PosteLigne')
class Postes extends Table {
  @override
  String get tableName => 'postes';

  IntColumn get id => integer().autoIncrement()();

  /// Code unique du poste (ex. 'P1'), colonne `code`.
  TextColumn get code => text().withLength(min: 1).unique()();

  /// Libellé descriptif du poste, colonne `libelle`.
  TextColumn get libelle => text().withLength(min: 1)();
}

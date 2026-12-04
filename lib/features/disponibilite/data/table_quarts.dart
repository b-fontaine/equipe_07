// Définition drift de la table `quarts` : noms en ASCII snake_case, horodatages en UTC.
import 'package:drift/drift.dart';

/// Une ligne de la table `quarts` (distincte de l'entité `Quart` du domaine).
@DataClassName('QuartLigne')
class Quarts extends Table {
  @override
  String get tableName => 'quarts';

  IntColumn get id => integer().autoIncrement()();

  /// Nom ou code du poste, colonne `poste`.
  TextColumn get poste => text().withLength(min: 1)();

  /// Début du quart en UTC, colonne `debut_utc`.
  DateTimeColumn get debutUtc => dateTime()();

  /// Fin du quart en UTC, colonne `fin_utc`.
  DateTimeColumn get finUtc => dateTime()();
}

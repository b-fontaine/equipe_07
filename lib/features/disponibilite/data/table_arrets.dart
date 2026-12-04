// Définition drift de la table `arrets` : noms en ASCII snake_case, clé étrangère vers `quarts`.
import 'package:drift/drift.dart';

import 'table_quarts.dart';

/// Une ligne de la table `arrets` (distincte de l'entité `Arret` du domaine).
@DataClassName('ArretLigne')
class Arrets extends Table {
  @override
  String get tableName => 'arrets';

  IntColumn get id => integer().autoIncrement()();

  /// Référence vers le quart concerné, colonne `quart_id`.
  IntColumn get quartId => integer().references(Quarts, #id)();

  /// Type d'arrêt (`pause`, `panne`, `changementSerie`), colonne `type`.
  TextColumn get type => text()();

  /// Début de l'arrêt en UTC, colonne `debut_utc`.
  DateTimeColumn get debutUtc => dateTime()();

  /// Fin de l'arrêt en UTC, colonne `fin_utc`.
  DateTimeColumn get finUtc => dateTime()();

  /// Commentaire sans nom de personne, colonne `commentaire`.
  TextColumn get commentaire => text().withDefault(const Constant(''))();
}

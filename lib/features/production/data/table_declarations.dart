// Définition drift de la table `declarations` : pièces produites/rebutées par quart et OF, sans identifiant d'opérateur.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import '../../disponibilite/data/table_quarts.dart';
import 'table_ordres_fabrication.dart';

/// Une ligne de la table `declarations`.
@DataClassName('DeclarationLigne')
class Declarations extends Table {
  @override
  String get tableName => 'declarations';

  IntColumn get id => integer().autoIncrement()();

  /// Référence vers le quart concerné, colonne `quart_id`.
  IntColumn get quartId => integer().references(Quarts, #id)();

  /// Référence vers l'ordre de fabrication concerné, colonne `ordre_fabrication_id`.
  IntColumn get ordreFabricationId =>
      integer().references(OrdresFabrication, #id)();

  /// Nombre total de pièces produites (>= 0), colonne `pieces_produites`.
  IntColumn get piecesProduites =>
      integer().check(piecesProduites.isBiggerOrEqualValue(0))();

  /// Nombre de pièces rebutées (entre 0 et le total produit).
  IntColumn get piecesRebutees => integer().check(
    piecesRebutees.isBiggerOrEqualValue(0) &
        piecesRebutees.isSmallerOrEqual(piecesProduites),
  )();

  /// Horodatage de la déclaration en UTC, colonne `declaree_le_utc`.
  DateTimeColumn get declareeLeUtc => dateTime()();
}

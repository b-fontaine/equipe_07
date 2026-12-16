// Définition drift de la table `ordres_fabrication` : noms en ASCII snake_case.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `ordres_fabrication` (distincte de l'entité `OrdreFabrication`).
@DataClassName('OrdreFabricationLigne')
class OrdresFabrication extends Table {
  @override
  String get tableName => 'ordres_fabrication';

  IntColumn get id => integer().autoIncrement()();

  /// Référence unique de l'OF (non vide), colonne `reference`.
  TextColumn get reference =>
      text().unique().check(reference.length.isBiggerThanValue(0))();

  /// Temps de cycle idéal en secondes par pièce (> 0), colonne `temps_cycle_ideal_secondes`.
  RealColumn get tempsCycleIdealSecondes =>
      real().check(tempsCycleIdealSecondes.isBiggerThanValue(0))();
}

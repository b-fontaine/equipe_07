// Définition drift de la table `ordres_fabrication` : noms en ASCII snake_case.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `ordres_fabrication`.
@DataClassName('OrdreFabricationLigne')
class OrdresFabrication extends Table {
  @override
  String get tableName => 'ordres_fabrication';

  IntColumn get id => integer().autoIncrement()();

  /// Référence unique de l'OF (ex. 'OF-2026-001'), colonne `reference`.
  TextColumn get reference => text().withLength(min: 1).unique()();

  /// Temps de cycle idéal en secondes (> 0), colonne `temps_cycle_ideal_secondes`.
  RealColumn get tempsCycleIdealSecondes =>
      real().check(tempsCycleIdealSecondes.isBiggerThanValue(0))();
}

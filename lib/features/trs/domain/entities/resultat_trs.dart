// Résultat complet du TRS d'un poste pour un quart avec sa décomposition.
import 'package:equatable/equatable.dart';

import '../../../disponibilite/domain/entities/quart.dart';
import '../../../disponibilite/domain/entities/resultat_disponibilite.dart';
import '../../../performance_qualite/domain/entities/resultat_performance_qualite.dart';

class ResultatTrs extends Equatable {
  const ResultatTrs({
    required this.quart,
    required this.disponibilite,
    required this.performanceQualite,
    required this.trsPourcent,
  });

  final Quart quart;
  final ResultatDisponibilite disponibilite;
  final ResultatPerformanceQualite performanceQualite;

  /// Pourcentage TRS entre 0 et 100, ou `null` si l'une des composantes est non calculable.
  final double? trsPourcent;

  String get trsFormate {
    final valeur = trsPourcent;
    if (valeur == null) return 'Non calculable';
    return '${valeur.toStringAsFixed(1).replaceAll('.', ',')} %';
  }

  @override
  List<Object?> get props => [
    quart,
    disponibilite,
    performanceQualite,
    trsPourcent,
  ];
}

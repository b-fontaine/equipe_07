// Résultat du calcul de performance et de qualité d'un poste pour un quart.
import 'package:equatable/equatable.dart';

class ResultatPerformanceQualite extends Equatable {
  const ResultatPerformanceQualite({
    required this.tempsMarcheMinutes,
    required this.totalPiecesProduites,
    required this.totalPiecesRebutees,
    required this.tempsUtileTheoriqueMinutes,
    required this.performancePourcent,
    required this.performancePlafonnee,
    required this.qualitePourcent,
  });

  final int tempsMarcheMinutes;
  final int totalPiecesProduites;
  final int totalPiecesRebutees;
  final double tempsUtileTheoriqueMinutes;

  /// Pourcentage entre 0 et 100 (plafonné à 100), ou `null` si temps de marche nul.
  final double? performancePourcent;

  /// Vrai lorsque la performance brute dépassait 100 % et a été plafonnée.
  final bool performancePlafonnee;

  /// Pourcentage entre 0 et 100, ou `null` si aucune pièce n'a été produite.
  final double? qualitePourcent;

  int get totalPiecesBonnes => totalPiecesProduites - totalPiecesRebutees;

  String get performanceFormatee => _formaterPourcent(performancePourcent);

  String get qualiteFormatee => _formaterPourcent(qualitePourcent);

  String get plafondLibelle =>
      performancePlafonnee ? 'oui (plafonnée à 100 %)' : 'non';

  String _formaterPourcent(double? valeur) {
    if (valeur == null) return 'Non calculable';
    return '${valeur.toStringAsFixed(1).replaceAll('.', ',')} %';
  }

  @override
  List<Object?> get props => [
    tempsMarcheMinutes,
    totalPiecesProduites,
    totalPiecesRebutees,
    tempsUtileTheoriqueMinutes,
    performancePourcent,
    performancePlafonnee,
    qualitePourcent,
  ];
}

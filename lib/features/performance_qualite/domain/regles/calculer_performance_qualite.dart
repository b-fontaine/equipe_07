// Règles pures de calcul de la performance (règle 4) et de la qualité (règle 5).
import '../entities/declaration_production.dart';
import '../entities/resultat_performance_qualite.dart';

/// Calcule la performance (plafonnée à 100 %) et la qualité d'un quart
/// à partir de son [tempsMarcheMinutes] et de ses [declarations].
ResultatPerformanceQualite calculerPerformanceQualite({
  required int tempsMarcheMinutes,
  required List<DeclarationProduction> declarations,
}) {
  var totalProduites = 0;
  var totalRebutees = 0;
  var tempsUtileSecondes = 0.0;

  for (final declaration in declarations) {
    totalProduites += declaration.piecesProduites;
    totalRebutees += declaration.piecesRebutees;
    tempsUtileSecondes +=
        declaration.piecesProduites * declaration.tempsCycleIdealSecondes;
  }

  final tempsUtileMinutes = tempsUtileSecondes / 60.0;

  final double? performancePourcent;
  final bool performancePlafonnee;
  if (tempsMarcheMinutes <= 0) {
    performancePourcent = null;
    performancePlafonnee = false;
  } else {
    final performanceBrute = (tempsUtileMinutes / tempsMarcheMinutes) * 100.0;
    if (performanceBrute > 100.0) {
      performancePourcent = 100.0;
      performancePlafonnee = true;
    } else {
      performancePourcent = performanceBrute;
      performancePlafonnee = false;
    }
  }

  final int piecesBonnes = totalProduites - totalRebutees;
  final double? qualitePourcent = totalProduites > 0
      ? (piecesBonnes / totalProduites) * 100.0
      : null;

  return ResultatPerformanceQualite(
    tempsMarcheMinutes: tempsMarcheMinutes,
    totalPiecesProduites: totalProduites,
    totalPiecesRebutees: totalRebutees,
    tempsUtileTheoriqueMinutes: tempsUtileMinutes,
    performancePourcent: performancePourcent,
    performancePlafonnee: performancePlafonnee,
    qualitePourcent: qualitePourcent,
  );
}

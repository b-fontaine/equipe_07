// Règle métier pure : calcul du TRS global (règle 6) à partir de la disponibilité (règles 1-3),
// de la performance et de la qualité (règles 4-5).
import '../../../disponibilite/domain/entities/arret.dart';
import '../../../disponibilite/domain/entities/quart.dart';
import '../../../disponibilite/domain/regles/calculer_disponibilite.dart';
import '../../../performance_qualite/domain/entities/declaration_production.dart';
import '../../../performance_qualite/domain/regles/calculer_performance_qualite.dart';
import '../entities/resultat_trs.dart';

ResultatTrs calculerTrs({
  required Quart quart,
  required List<Arret> arrets,
  required List<DeclarationProduction> declarations,
}) {
  final disponibilite = calculerDisponibilite(quart, arrets);
  final performanceQualite = calculerPerformanceQualite(
    tempsMarcheMinutes: disponibilite.tempsMarcheMinutes,
    declarations: declarations,
  );

  final disp = disponibilite.disponibilitePourcent;
  final perf = performanceQualite.performancePourcent;
  final qual = performanceQualite.qualitePourcent;

  final double? trsPourcent = (disp == null || perf == null || qual == null)
      ? null
      : (disp / 100.0) * (perf / 100.0) * (qual / 100.0) * 100.0;

  return ResultatTrs(
    quart: quart,
    disponibilite: disponibilite,
    performanceQualite: performanceQualite,
    trsPourcent: trsPourcent,
  );
}

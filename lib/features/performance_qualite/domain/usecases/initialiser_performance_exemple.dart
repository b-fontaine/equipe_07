// Cas d'usage : insère des OF et déclarations d'exemple si la table des OF est vide.
import '../../../disponibilite/domain/repositories/disponibilite_repository.dart';
import '../repositories/performance_qualite_repository.dart';

class InitialiserPerformanceExemple {
  const InitialiserPerformanceExemple(
    this._disponibiliteRepository,
    this._performanceRepository,
  );

  final DisponibiliteRepository _disponibiliteRepository;
  final PerformanceQualiteRepository _performanceRepository;

  Future<void> call() async {
    final existants = await _performanceRepository.listerOrdresFabrication();
    if (existants.isNotEmpty) return;

    final quarts = await _disponibiliteRepository.listerQuarts();
    if (quarts.isEmpty) return;

    final ofId = await _performanceRepository.creerOrdreFabrication(
      reference: 'OF-2026-001',
      tempsCycleIdealSecondes: 30,
    );

    final poste1 = quarts.where((q) => q.poste.startsWith('Poste 1'));
    if (poste1.isNotEmpty) {
      final q1 = poste1.first;
      // Poste 1 (390 min de marche) : 702 pièces produites, 18 rebuts -> Perf 90,0 %, Qualité 97,4 %.
      await _performanceRepository.enregistrerDeclaration(
        quartId: q1.id,
        ordreFabricationId: ofId,
        piecesProduites: 702,
        piecesRebutees: 18,
        declareeLeUtc: q1.finUtc.toUtc(),
      );
    }

    final poste2 = quarts.where((q) => q.poste.startsWith('Poste 2'));
    if (poste2.isNotEmpty) {
      final q2 = poste2.first;
      // Poste 2 (450 min de marche) : 950 pièces produites -> Perf plafonnée à 100,0 %, Qualité 98,0 %.
      await _performanceRepository.enregistrerDeclaration(
        quartId: q2.id,
        ordreFabricationId: ofId,
        piecesProduites: 950,
        piecesRebutees: 19,
        declareeLeUtc: q2.finUtc.toUtc(),
      );
    }
  }
}

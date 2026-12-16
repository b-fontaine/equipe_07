// Cas d'usage : consulter le TRS d'un poste pour un quart avec sa décomposition.
import '../../../disponibilite/domain/repositories/disponibilite_repository.dart';
import '../../../performance_qualite/domain/repositories/performance_qualite_repository.dart';
import '../entities/resultat_trs.dart';
import '../regles/calculer_trs.dart';

class ConsulterTrs {
  const ConsulterTrs(
    this._disponibiliteRepository,
    this._performanceQualiteRepository,
  );

  final DisponibiliteRepository _disponibiliteRepository;
  final PerformanceQualiteRepository _performanceQualiteRepository;

  Future<ResultatTrs?> call(int quartId) async {
    final quart = await _disponibiliteRepository.lireQuart(quartId);
    if (quart == null) return null;

    final arrets = await _disponibiliteRepository.listerArretsPourQuart(
      quartId,
    );
    final declarations = await _performanceQualiteRepository
        .listerDeclarationsPourQuart(quartId);

    return calculerTrs(
      quart: quart,
      arrets: arrets,
      declarations: declarations,
    );
  }
}

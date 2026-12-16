// Cas d'usage : consulter la performance et la qualité d'un quart (réservé au Responsable).
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../../../disponibilite/domain/regles/calculer_disponibilite.dart';
import '../../../disponibilite/domain/repositories/disponibilite_repository.dart';
import '../entities/declaration_production.dart';
import '../entities/resultat_performance_qualite.dart';
import '../regles/calculer_performance_qualite.dart';
import '../repositories/performance_qualite_repository.dart';

class DetailPerformanceQualite {
  const DetailPerformanceQualite({
    required this.resultat,
    required this.declarations,
  });

  final ResultatPerformanceQualite resultat;
  final List<DeclarationProduction> declarations;
}

class ConsulterPerformanceQualite {
  const ConsulterPerformanceQualite(
    this._disponibiliteRepository,
    this._performanceRepository,
    this._utilisateur,
  );

  static const _garde = RequireRole({Role.responsable});

  final DisponibiliteRepository _disponibiliteRepository;
  final PerformanceQualiteRepository _performanceRepository;
  final UtilisateurCourant _utilisateur;

  Future<ResultatPerformanceQualite> call(int quartId) async {
    final detail = await avecDeclarations(quartId);
    return detail.resultat;
  }

  Future<DetailPerformanceQualite> avecDeclarations(int quartId) async {
    _garde.verifier(_utilisateur);

    final quart = await _disponibiliteRepository.lireQuart(quartId);
    if (quart == null) {
      throw StateError('Quart $quartId introuvable.');
    }

    final arrets = await _disponibiliteRepository.listerArretsPourQuart(
      quartId,
    );
    final disponibilite = calculerDisponibilite(quart, arrets);
    final declarations = await _performanceRepository
        .listerDeclarationsPourQuart(quartId);

    final resultat = calculerPerformanceQualite(
      tempsMarcheMinutes: disponibilite.tempsMarcheMinutes,
      declarations: declarations,
    );

    return DetailPerformanceQualite(
      resultat: resultat,
      declarations: declarations,
    );
  }
}

// Cas d'usage : consulter la disponibilité d'un poste pour un quart donné.
import '../entities/resultat_disponibilite.dart';
import '../regles/calculer_disponibilite.dart';
import '../repositories/disponibilite_repository.dart';

class ConsulterDisponibilite {
  const ConsulterDisponibilite(this._repository);

  final DisponibiliteRepository _repository;

  Future<ResultatDisponibilite?> call(int quartId) async {
    final quart = await _repository.lireQuart(quartId);
    if (quart == null) return null;
    final arrets = await _repository.listerArretsPourQuart(quartId);
    return calculerDisponibilite(quart, arrets);
  }
}

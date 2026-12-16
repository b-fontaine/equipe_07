// Cas d'usage : insère les 3 quarts d'exemple au démarrage si la base est vide.
import '../entities/arret.dart';
import '../repositories/disponibilite_repository.dart';

class InitialiserQuartsExemple {
  const InitialiserQuartsExemple(this._repository);

  final DisponibiliteRepository _repository;

  Future<void> call() async {
    final existants = await _repository.listerQuarts();
    if (existants.isNotEmpty) return;

    // 1. Quart de 480 min avec pause 30 min, panne 45 min et changement de série 15 min (86,7 %).
    final q1Debut = DateTime.utc(2026, 10, 5, 4, 0);
    final q1 = await _repository.creerQuart(
      poste: 'Poste 1 · 86,7 %',
      debutUtc: q1Debut,
      finUtc: q1Debut.add(const Duration(minutes: 480)),
    );
    await _repository.ajouterArret(
      quartId: q1,
      type: TypeArret.pause,
      debutUtc: q1Debut.add(const Duration(minutes: 120)),
      finUtc: q1Debut.add(const Duration(minutes: 150)),
    );
    await _repository.ajouterArret(
      quartId: q1,
      type: TypeArret.panne,
      debutUtc: q1Debut.add(const Duration(minutes: 200)),
      finUtc: q1Debut.add(const Duration(minutes: 245)),
    );
    await _repository.ajouterArret(
      quartId: q1,
      type: TypeArret.changementSerie,
      debutUtc: q1Debut.add(const Duration(minutes: 300)),
      finUtc: q1Debut.add(const Duration(minutes: 315)),
    );

    // 2. Quart du 6 octobre 2026 (06:00-14:00 Paris = 04:00-12:00 UTC) avec panne tronquée (93,8 %).
    final q2 = await _repository.creerQuart(
      poste: 'Poste 2 · 93,8 %',
      debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
      finUtc: DateTime.utc(2026, 10, 6, 12, 0),
    );
    await _repository.ajouterArret(
      quartId: q2,
      type: TypeArret.panne,
      debutUtc: DateTime.utc(2026, 10, 6, 11, 30),
      finUtc: DateTime.utc(2026, 10, 6, 12, 30),
    );

    // 3. Quart de 480 min sans aucun arrêt (100,0 %).
    final q3Debut = DateTime.utc(2026, 10, 7, 4, 0);
    await _repository.creerQuart(
      poste: 'Poste 3 · 100,0 %',
      debutUtc: q3Debut,
      finUtc: q3Debut.add(const Duration(minutes: 480)),
    );
  }
}

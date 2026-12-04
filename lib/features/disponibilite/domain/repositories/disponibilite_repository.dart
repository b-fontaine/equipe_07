// Contrat d'accès aux quarts et arrêts pour le calcul de disponibilité.
import '../entities/arret.dart';
import '../entities/quart.dart';

abstract interface class DisponibiliteRepository {
  Future<List<Quart>> listerQuarts();

  Future<Quart?> lireQuart(int quartId);

  Future<List<Arret>> listerArretsPourQuart(int quartId);

  Future<int> creerQuart({
    required String poste,
    required DateTime debutUtc,
    required DateTime finUtc,
  });

  Future<int> ajouterArret({
    required int quartId,
    required TypeArret type,
    required DateTime debutUtc,
    required DateTime finUtc,
    String commentaire = '',
  });
}

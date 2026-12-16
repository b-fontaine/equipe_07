// Contrat pour l'initialisation en lot du jeu de démonstration (Story S4).
import '../../../disponibilite/domain/entities/arret.dart';

abstract interface class SeedRepository {
  Future<bool> baseEstVide();

  Future<void> insererJeuDemonstration({
    required List<({String code, String libelle})> postes,
    required List<({String reference, double tempsCycleIdealSecondes})>
    ordresFabrication,
    required List<({String poste, DateTime debutUtc, DateTime finUtc})> quarts,
    required List<
      ({
        int quartIndex,
        TypeArret type,
        DateTime debutUtc,
        DateTime finUtc,
        String commentaire,
      })
    >
    arrets,
    required List<
      ({
        int quartIndex,
        int ofIndex,
        int piecesProduites,
        int piecesRebutees,
        DateTime declareeLeUtc,
      })
    >
    declarations,
  });
}

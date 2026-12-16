// Contrat d'accès aux ordres de fabrication et déclarations de production.
import '../entities/declaration_production.dart';
import '../entities/ordre_fabrication.dart';

abstract interface class PerformanceQualiteRepository {
  Future<List<OrdreFabrication>> listerOrdresFabrication();

  Future<int> creerOrdreFabrication({
    required String reference,
    required double tempsCycleIdealSecondes,
  });

  Future<List<DeclarationProduction>> listerDeclarationsPourQuart(int quartId);

  Future<int> enregistrerDeclaration({
    required int quartId,
    required int ordreFabricationId,
    required int piecesProduites,
    required int piecesRebutees,
    required DateTime declareeLeUtc,
  });
}

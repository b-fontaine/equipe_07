// Implémentation drift du contrat PerformanceQualiteRepository.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/declaration_production.dart';
import '../domain/entities/ordre_fabrication.dart';
import '../domain/repositories/performance_qualite_repository.dart';

class PerformanceQualiteRepositoryDrift
    implements PerformanceQualiteRepository {
  PerformanceQualiteRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<List<OrdreFabrication>> listerOrdresFabrication() async {
    final requete = _base.select(_base.ordresFabrication)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    final lignes = await requete.get();
    return lignes
        .map(
          (l) => OrdreFabrication(
            id: l.id,
            reference: l.reference,
            tempsCycleIdealSecondes: l.tempsCycleIdealSecondes,
          ),
        )
        .toList();
  }

  @override
  Future<int> creerOrdreFabrication({
    required String reference,
    required double tempsCycleIdealSecondes,
  }) {
    return _base
        .into(_base.ordresFabrication)
        .insert(
          OrdresFabricationCompanion.insert(
            reference: reference,
            tempsCycleIdealSecondes: tempsCycleIdealSecondes,
          ),
        );
  }

  @override
  Future<List<DeclarationProduction>> listerDeclarationsPourQuart(
    int quartId,
  ) async {
    final requete =
        _base.select(_base.declarationsProduction).join([
            innerJoin(
              _base.ordresFabrication,
              _base.ordresFabrication.id.equalsExp(
                _base.declarationsProduction.ordreFabricationId,
              ),
            ),
          ])
          ..where(_base.declarationsProduction.quartId.equals(quartId))
          ..orderBy([
            OrderingTerm.asc(_base.declarationsProduction.declareeLeUtc),
          ]);

    final lignes = await requete.get();
    return lignes.map((ligne) {
      final d = ligne.readTable(_base.declarationsProduction);
      final of = ligne.readTable(_base.ordresFabrication);
      return DeclarationProduction(
        id: d.id,
        quartId: d.quartId,
        ordreFabricationId: d.ordreFabricationId,
        ordreReference: of.reference,
        tempsCycleIdealSecondes: of.tempsCycleIdealSecondes,
        piecesProduites: d.piecesProduites,
        piecesRebutees: d.piecesRebutees,
        declareeLeUtc: d.declareeLeUtc.toUtc(),
      );
    }).toList();
  }

  @override
  Future<int> enregistrerDeclaration({
    required int quartId,
    required int ordreFabricationId,
    required int piecesProduites,
    required int piecesRebutees,
    required DateTime declareeLeUtc,
  }) {
    return _base
        .into(_base.declarationsProduction)
        .insert(
          DeclarationsProductionCompanion.insert(
            quartId: quartId,
            ordreFabricationId: ordreFabricationId,
            piecesProduites: piecesProduites,
            piecesRebutees: piecesRebutees,
            declareeLeUtc: declareeLeUtc.toUtc(),
          ),
        );
  }
}

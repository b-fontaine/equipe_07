// Implémentation Drift du seed en lot (batch) pour insérer ~3 000 lignes rapidement.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../../disponibilite/domain/entities/arret.dart';
import '../domain/repositories/seed_repository.dart';

class SeedRepositoryDrift implements SeedRepository {
  const SeedRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<bool> baseEstVide() async {
    final premier = await (_base.select(_base.quarts)..limit(1)).get();
    return premier.isEmpty;
  }

  @override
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
  }) async {
    await _base.transaction(() async {
      await _base.batch((batch) {
        batch.insertAll(
          _base.postes,
          postes.map(
            (p) => PostesCompanion.insert(code: p.code, libelle: p.libelle),
          ),
        );
        batch.insertAll(
          _base.ordresFabrication,
          ordresFabrication.map(
            (of) => OrdresFabricationCompanion.insert(
              reference: of.reference,
              tempsCycleIdealSecondes: of.tempsCycleIdealSecondes,
            ),
          ),
        );
      });

      final quartIds = <int>[];
      for (final q in quarts) {
        final id = await _base
            .into(_base.quarts)
            .insert(
              QuartsCompanion.insert(
                poste: q.poste,
                debutUtc: q.debutUtc.toUtc(),
                finUtc: q.finUtc.toUtc(),
              ),
            );
        quartIds.add(id);
      }

      final ofLignes = await _base.select(_base.ordresFabrication).get();
      final ofIds = ofLignes.map((o) => o.id).toList();

      await _base.batch((batch) {
        batch.insertAll(
          _base.arrets,
          arrets.map(
            (a) => ArretsCompanion.insert(
              quartId: quartIds[a.quartIndex],
              type: a.type.name,
              debutUtc: a.debutUtc.toUtc(),
              finUtc: a.finUtc.toUtc(),
              commentaire: Value(a.commentaire),
            ),
          ),
        );
        batch.insertAll(
          _base.declarations,
          declarations.map(
            (d) => DeclarationsCompanion.insert(
              quartId: quartIds[d.quartIndex],
              ordreFabricationId: ofIds[d.ofIndex],
              piecesProduites: d.piecesProduites,
              piecesRebutees: d.piecesRebutees,
              declareeLeUtc: d.declareeLeUtc.toUtc(),
            ),
          ),
        );
      });
    });
  }
}

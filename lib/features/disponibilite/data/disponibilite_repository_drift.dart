// Implémentation SQLite (drift) du repository de disponibilité.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/quart.dart';
import '../domain/repositories/disponibilite_repository.dart';

class DisponibiliteRepositoryDrift implements DisponibiliteRepository {
  const DisponibiliteRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<List<Quart>> listerQuarts() async {
    final lignes = await (_base.select(
      _base.quarts,
    )..orderBy([(q) => OrderingTerm.desc(q.debutUtc)])).get();
    return lignes.map(_versQuart).toList();
  }

  @override
  Future<Quart?> lireQuart(int quartId) async {
    final ligne = await (_base.select(
      _base.quarts,
    )..where((q) => q.id.equals(quartId))).getSingleOrNull();
    return ligne == null ? null : _versQuart(ligne);
  }

  @override
  Future<List<Arret>> listerArretsPourQuart(int quartId) async {
    final lignes =
        await (_base.select(_base.arrets)
              ..where((a) => a.quartId.equals(quartId))
              ..orderBy([(a) => OrderingTerm.asc(a.debutUtc)]))
            .get();
    return lignes.map(_versArret).toList();
  }

  @override
  Future<int> creerQuart({
    required String poste,
    required DateTime debutUtc,
    required DateTime finUtc,
  }) {
    return _base
        .into(_base.quarts)
        .insert(
          QuartsCompanion.insert(
            poste: poste,
            debutUtc: debutUtc.toUtc(),
            finUtc: finUtc.toUtc(),
          ),
        );
  }

  @override
  Future<int> ajouterArret({
    required int quartId,
    required TypeArret type,
    required DateTime debutUtc,
    required DateTime finUtc,
    String commentaire = '',
  }) {
    return _base
        .into(_base.arrets)
        .insert(
          ArretsCompanion.insert(
            quartId: quartId,
            type: type.name,
            debutUtc: debutUtc.toUtc(),
            finUtc: finUtc.toUtc(),
            commentaire: Value(commentaire),
          ),
        );
  }

  Quart _versQuart(QuartLigne ligne) => Quart(
    id: ligne.id,
    poste: ligne.poste,
    debutUtc: ligne.debutUtc.toUtc(),
    finUtc: ligne.finUtc.toUtc(),
  );

  Arret _versArret(ArretLigne ligne) => Arret(
    id: ligne.id,
    quartId: ligne.quartId,
    type: TypeArret.values.byName(ligne.type),
    debutUtc: ligne.debutUtc.toUtc(),
    finUtc: ligne.finUtc.toUtc(),
    commentaire: ligne.commentaire,
  );
}

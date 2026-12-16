// Entité métier représentant un arrêt sur un quart (pause, panne, changement de série).
import 'package:equatable/equatable.dart';

enum TypeArret {
  pause('Pause'),
  panne('Panne'),
  changementSerie('Changement de série');

  const TypeArret(this.libelle);

  final String libelle;

  /// Seule la pause est un arrêt planifié déduit du temps d'ouverture pour obtenir le temps requis.
  bool get estPlanifie => this == TypeArret.pause;
}

class Arret extends Equatable {
  const Arret({
    required this.id,
    required this.quartId,
    required this.type,
    required this.debutUtc,
    required this.finUtc,
    this.commentaire = '',
  });

  final int id;
  final int quartId;
  final TypeArret type;
  final DateTime debutUtc;
  final DateTime finUtc;
  final String commentaire;

  @override
  List<Object?> get props => [id, quartId, type, debutUtc, finUtc, commentaire];
}

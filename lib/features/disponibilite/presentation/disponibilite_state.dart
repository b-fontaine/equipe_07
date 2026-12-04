// États de l'écran de disponibilité (immuables, comparables par valeur).
import 'package:equatable/equatable.dart';

import '../domain/entities/quart.dart';
import '../domain/entities/resultat_disponibilite.dart';

sealed class DisponibiliteState extends Equatable {
  const DisponibiliteState();

  @override
  List<Object?> get props => [];
}

final class DisponibiliteChargement extends DisponibiliteState {
  const DisponibiliteChargement();
}

final class DisponibilitePret extends DisponibiliteState {
  const DisponibilitePret({
    required this.quarts,
    this.quartSelectionne,
    this.resultat,
  });

  final List<Quart> quarts;
  final Quart? quartSelectionne;
  final ResultatDisponibilite? resultat;

  @override
  List<Object?> get props => [quarts, quartSelectionne, resultat];
}

final class DisponibiliteErreur extends DisponibiliteState {
  const DisponibiliteErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

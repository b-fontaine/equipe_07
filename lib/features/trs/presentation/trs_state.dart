// États de l'écran TRS (immuables, comparables par valeur).
import 'package:equatable/equatable.dart';

import '../../disponibilite/domain/entities/quart.dart';
import '../domain/entities/resultat_trs.dart';

sealed class TrsState extends Equatable {
  const TrsState();

  @override
  List<Object?> get props => [];
}

final class TrsChargement extends TrsState {
  const TrsChargement();
}

final class TrsPret extends TrsState {
  const TrsPret({required this.quarts, this.quartSelectionne, this.resultat});

  final List<Quart> quarts;
  final Quart? quartSelectionne;
  final ResultatTrs? resultat;

  @override
  List<Object?> get props => [quarts, quartSelectionne, resultat];
}

final class TrsErreur extends TrsState {
  const TrsErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

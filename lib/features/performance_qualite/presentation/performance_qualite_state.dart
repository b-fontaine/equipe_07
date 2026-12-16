// États de l'écran de performance et qualité.
import 'package:equatable/equatable.dart';

import '../../disponibilite/domain/entities/quart.dart';
import '../domain/entities/declaration_production.dart';
import '../domain/entities/resultat_performance_qualite.dart';

sealed class PerformanceQualiteState extends Equatable {
  const PerformanceQualiteState();

  @override
  List<Object?> get props => [];
}

/// Les données sont en cours de chargement.
final class PerformanceQualiteChargement extends PerformanceQualiteState {
  const PerformanceQualiteChargement();
}

/// L'écran est prêt : liste des quarts, quart sélectionné, déclarations et bilan.
final class PerformanceQualitePret extends PerformanceQualiteState {
  const PerformanceQualitePret({
    required this.quarts,
    this.quartSelectionne,
    this.declarations = const [],
    this.resultat,
  });

  final List<Quart> quarts;
  final Quart? quartSelectionne;
  final List<DeclarationProduction> declarations;
  final ResultatPerformanceQualite? resultat;

  @override
  List<Object?> get props => [quarts, quartSelectionne, declarations, resultat];
}

/// L'utilisateur courant n'a pas le rôle requis pour consulter la performance.
final class PerformanceQualiteRefusee extends PerformanceQualiteState {
  const PerformanceQualiteRefusee(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Une erreur inattendue empêche d'afficher l'écran.
final class PerformanceQualiteErreur extends PerformanceQualiteState {
  const PerformanceQualiteErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

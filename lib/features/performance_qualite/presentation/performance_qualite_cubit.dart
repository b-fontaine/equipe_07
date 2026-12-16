// Cubit de l'écran de performance et qualité : appelle uniquement des cas d'usage.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/roles/require_role.dart';
import '../../disponibilite/domain/entities/quart.dart';
import '../../disponibilite/domain/usecases/lister_quarts.dart';
import '../domain/usecases/consulter_performance_qualite.dart';
import 'performance_qualite_state.dart';

class PerformanceQualiteCubit extends Cubit<PerformanceQualiteState> {
  PerformanceQualiteCubit({
    required this._listerQuarts,
    required this._consulterPerformanceQualite,
  }) : super(const PerformanceQualiteChargement());

  final ListerQuarts _listerQuarts;
  final ConsulterPerformanceQualite _consulterPerformanceQualite;

  Future<void> charger() async {
    try {
      final quarts = await _listerQuarts();
      if (quarts.isEmpty) {
        emit(const PerformanceQualitePret(quarts: []));
        return;
      }
      final premier = quarts.first;
      final detail = await _consulterPerformanceQualite.avecDeclarations(
        premier.id,
      );
      emit(
        PerformanceQualitePret(
          quarts: quarts,
          quartSelectionne: premier,
          declarations: detail.declarations,
          resultat: detail.resultat,
        ),
      );
    } on AccesRefuse catch (refus) {
      emit(PerformanceQualiteRefusee(refus.toString()));
    } catch (e) {
      emit(PerformanceQualiteErreur('Erreur lors du chargement : $e'));
    }
  }

  Future<void> selectionnerQuart(Quart quart) async {
    final actuel = state;
    final quarts = actuel is PerformanceQualitePret
        ? actuel.quarts
        : <Quart>[quart];
    try {
      final detail = await _consulterPerformanceQualite.avecDeclarations(
        quart.id,
      );
      emit(
        PerformanceQualitePret(
          quarts: quarts,
          quartSelectionne: quart,
          declarations: detail.declarations,
          resultat: detail.resultat,
        ),
      );
    } on AccesRefuse catch (refus) {
      emit(PerformanceQualiteRefusee(refus.toString()));
    } catch (e) {
      emit(PerformanceQualiteErreur('Erreur lors du calcul : $e'));
    }
  }
}

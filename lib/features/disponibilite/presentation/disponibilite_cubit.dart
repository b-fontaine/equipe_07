// Cubit de l'écran de disponibilité : appelle uniquement les cas d'usage du domaine.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/quart.dart';
import '../domain/usecases/consulter_disponibilite.dart';
import '../domain/usecases/lister_quarts.dart';
import 'disponibilite_state.dart';

class DisponibiliteCubit extends Cubit<DisponibiliteState> {
  DisponibiliteCubit({
    required this._listerQuarts,
    required this._consulterDisponibilite,
  }) : super(const DisponibiliteChargement());

  final ListerQuarts _listerQuarts;
  final ConsulterDisponibilite _consulterDisponibilite;

  Future<void> charger() async {
    try {
      final quarts = await _listerQuarts();
      if (quarts.isEmpty) {
        emit(const DisponibilitePret(quarts: []));
        return;
      }
      final premier = quarts.first;
      final resultat = await _consulterDisponibilite(premier.id);
      emit(
        DisponibilitePret(
          quarts: quarts,
          quartSelectionne: premier,
          resultat: resultat,
        ),
      );
    } catch (e) {
      emit(DisponibiliteErreur('Erreur lors du chargement : $e'));
    }
  }

  Future<void> selectionnerQuart(Quart quart) async {
    final actuel = state;
    final quarts = actuel is DisponibilitePret ? actuel.quarts : <Quart>[quart];
    try {
      final resultat = await _consulterDisponibilite(quart.id);
      emit(
        DisponibilitePret(
          quarts: quarts,
          quartSelectionne: quart,
          resultat: resultat,
        ),
      );
    } catch (e) {
      emit(DisponibiliteErreur('Erreur lors du calcul : $e'));
    }
  }
}

// Cubit de l'écran TRS : appelle uniquement les cas d'usage du domaine.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../disponibilite/domain/entities/quart.dart';
import '../../disponibilite/domain/usecases/lister_quarts.dart';
import '../domain/usecases/consulter_trs.dart';
import 'trs_state.dart';

class TrsCubit extends Cubit<TrsState> {
  TrsCubit({required this._listerQuarts, required this._consulterTrs})
    : super(const TrsChargement());

  final ListerQuarts _listerQuarts;
  final ConsulterTrs _consulterTrs;

  Future<void> charger() async {
    try {
      final quarts = await _listerQuarts();
      if (quarts.isEmpty) {
        emit(const TrsPret(quarts: []));
        return;
      }
      final premier = quarts.first;
      final resultat = await _consulterTrs(premier.id);
      emit(
        TrsPret(quarts: quarts, quartSelectionne: premier, resultat: resultat),
      );
    } catch (e) {
      emit(TrsErreur('Erreur lors du chargement : $e'));
    }
  }

  Future<void> selectionnerQuart(Quart quart) async {
    final actuel = state;
    final quarts = actuel is TrsPret ? actuel.quarts : <Quart>[quart];
    try {
      final resultat = await _consulterTrs(quart.id);
      emit(
        TrsPret(quarts: quarts, quartSelectionne: quart, resultat: resultat),
      );
    } catch (e) {
      emit(TrsErreur('Erreur lors du calcul : $e'));
    }
  }
}

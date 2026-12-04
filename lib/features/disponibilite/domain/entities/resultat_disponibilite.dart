// Résultat du calcul de disponibilité d'un poste pour un quart.
import 'package:equatable/equatable.dart';

class ResultatDisponibilite extends Equatable {
  const ResultatDisponibilite({
    required this.tempsOuvertureMinutes,
    required this.tempsRequisMinutes,
    required this.tempsMarcheMinutes,
    required this.disponibilitePourcent,
  });

  final int tempsOuvertureMinutes;
  final int tempsRequisMinutes;
  final int tempsMarcheMinutes;

  /// Pourcentage entre 0 et 100, ou `null` si le temps requis est nul.
  final double? disponibilitePourcent;

  String get disponibiliteFormatee {
    final valeur = disponibilitePourcent;
    if (valeur == null) return 'Non calculable';
    return '${valeur.toStringAsFixed(1).replaceAll('.', ',')} %';
  }

  @override
  List<Object?> get props => [
    tempsOuvertureMinutes,
    tempsRequisMinutes,
    tempsMarcheMinutes,
    disponibilitePourcent,
  ];
}

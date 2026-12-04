// Règle métier pure : calcul de la disponibilité à partir des horodatages UTC et des arrêts tronqués.
import 'dart:math' as math;

import '../entities/arret.dart';
import '../entities/quart.dart';
import '../entities/resultat_disponibilite.dart';

ResultatDisponibilite calculerDisponibilite(Quart quart, List<Arret> arrets) {
  final debutQuart = quart.debutUtc.toUtc();
  final finQuart = quart.finUtc.toUtc();

  final tempsOuverture = math.max(0, finQuart.difference(debutQuart).inMinutes);

  var minutesPause = 0;
  var minutesArretNonPlanifie = 0;

  for (final arret in arrets) {
    final dureeTronquee = _dureeTronqueeMinutes(
      arret.debutUtc.toUtc(),
      arret.finUtc.toUtc(),
      debutQuart,
      finQuart,
    );
    if (arret.type.estPlanifie) {
      minutesPause += dureeTronquee;
    } else {
      minutesArretNonPlanifie += dureeTronquee;
    }
  }

  final tempsRequis = math.max(0, tempsOuverture - minutesPause);
  final tempsMarche = math.max(0, tempsRequis - minutesArretNonPlanifie);
  final disponibilitePourcent = tempsRequis > 0
      ? (tempsMarche / tempsRequis) * 100.0
      : null;

  return ResultatDisponibilite(
    tempsOuvertureMinutes: tempsOuverture,
    tempsRequisMinutes: tempsRequis,
    tempsMarcheMinutes: tempsMarche,
    disponibilitePourcent: disponibilitePourcent,
  );
}

int _dureeTronqueeMinutes(
  DateTime debutArret,
  DateTime finArret,
  DateTime debutQuart,
  DateTime finQuart,
) {
  final debutEffectif = debutArret.isBefore(debutQuart)
      ? debutQuart
      : debutArret;
  final finEffectif = finArret.isAfter(finQuart) ? finQuart : finArret;
  if (!finEffectif.isAfter(debutEffectif)) return 0;
  return finEffectif.difference(debutEffectif).inMinutes;
}

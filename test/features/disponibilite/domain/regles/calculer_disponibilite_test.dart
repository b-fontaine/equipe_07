// Tests unitaires de la règle métier calculerDisponibilite (couche domain).
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/disponibilite/domain/regles/calculer_disponibilite.dart';

void main() {
  group('calculerDisponibilite', () {
    test('quart de 480 min avec pause 30 min, panne 45 min et changement de série 15 min', () {
      final debut = DateTime.utc(2026, 10, 6, 4, 0);
      final quart = Quart(
        id: 1,
        poste: 'Poste 1',
        debutUtc: debut,
        finUtc: debut.add(const Duration(minutes: 480)),
      );
      final arrets = [
        Arret(
          id: 1,
          quartId: 1,
          type: TypeArret.pause,
          debutUtc: debut.add(const Duration(minutes: 120)),
          finUtc: debut.add(const Duration(minutes: 150)),
        ),
        Arret(
          id: 2,
          quartId: 1,
          type: TypeArret.panne,
          debutUtc: debut.add(const Duration(minutes: 200)),
          finUtc: debut.add(const Duration(minutes: 245)),
        ),
        Arret(
          id: 3,
          quartId: 1,
          type: TypeArret.changementSerie,
          debutUtc: debut.add(const Duration(minutes: 300)),
          finUtc: debut.add(const Duration(minutes: 315)),
        ),
      ];

      final resultat = calculerDisponibilite(quart, arrets);

      expect(resultat.tempsOuvertureMinutes, 480);
      expect(resultat.tempsRequisMinutes, 450);
      expect(resultat.tempsMarcheMinutes, 390);
      expect(resultat.disponibiliteFormatee, '86,7 %');
    });

    test('quart du 6 octobre 2026 (06:00-14:00 Paris = 04:00-12:00 UTC) avec panne 13:30-14:30 tronquée à 30 min', () {
      final quart = Quart(
        id: 2,
        poste: 'Poste 1',
        debutUtc: DateTime.utc(2026, 10, 6, 4, 0),
        finUtc: DateTime.utc(2026, 10, 6, 12, 0),
      );
      final arrets = [
        Arret(
          id: 4,
          quartId: 2,
          type: TypeArret.panne,
          debutUtc: DateTime.utc(2026, 10, 6, 11, 30),
          finUtc: DateTime.utc(2026, 10, 6, 12, 30),
        ),
      ];

      final resultat = calculerDisponibilite(quart, arrets);

      expect(resultat.tempsOuvertureMinutes, 480);
      expect(resultat.tempsRequisMinutes, 480);
      expect(resultat.tempsMarcheMinutes, 450);
      expect(resultat.disponibiliteFormatee, '93,8 %');
    });

    test('quart de 480 min sans aucun arrêt donne 100,0 %', () {
      final debut = DateTime.utc(2026, 10, 6, 4, 0);
      final quart = Quart(
        id: 3,
        poste: 'Poste 1',
        debutUtc: debut,
        finUtc: debut.add(const Duration(minutes: 480)),
      );

      final resultat = calculerDisponibilite(quart, const []);

      expect(resultat.tempsOuvertureMinutes, 480);
      expect(resultat.tempsRequisMinutes, 480);
      expect(resultat.tempsMarcheMinutes, 480);
      expect(resultat.disponibiliteFormatee, '100,0 %');
    });

    test('quart avec temps requis nul est non calculable sans erreur', () {
      final debut = DateTime.utc(2026, 10, 6, 4, 0);
      final quart = Quart(
        id: 4,
        poste: 'Poste 1',
        debutUtc: debut,
        finUtc: debut.add(const Duration(minutes: 60)),
      );
      final arrets = [
        Arret(
          id: 5,
          quartId: 4,
          type: TypeArret.pause,
          debutUtc: debut,
          finUtc: debut.add(const Duration(minutes: 60)),
        ),
      ];

      final resultat = calculerDisponibilite(quart, arrets);

      expect(resultat.tempsRequisMinutes, 0);
      expect(resultat.disponibilitePourcent, isNull);
      expect(resultat.disponibiliteFormatee, 'Non calculable');
    });
  });
}

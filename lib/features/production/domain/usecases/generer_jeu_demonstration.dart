// Cas d'usage (Story S4) : génère le jeu de démonstration à graine fixe
// (6 postes, 90 quarts/poste, ~3 000 déclarations et arrêts, dont la nuit du 24->25 oct 2026).
import 'dart:math';

import '../../../disponibilite/domain/entities/arret.dart';
import '../repositories/seed_repository.dart';

class GenererJeuDemonstration {
  const GenererJeuDemonstration(this._repository);

  static const int graineFixe = 42;
  static const int nombrePostes = 6;
  static const int quartsParPoste = 90;

  static const _commentairesPause = ['Pause équipe', 'Relève de quart'];
  static const _commentairesPanne = [
    'Capteur encrassé',
    'Bourrage convoyeur',
    'Défaut alimentation',
  ];
  static const _commentairesChangement = [
    'Changement de bobine',
    'Réglage outillage',
  ];

  final SeedRepository _repository;

  Future<void> call() async {
    if (!await _repository.baseEstVide()) return;

    final alea = Random(graineFixe);

    final postes = [
      for (var i = 1; i <= nombrePostes; i++)
        (code: 'P$i', libelle: 'Poste $i · Ligne 4'),
    ];

    const ordresFabrication = [
      (reference: 'OF-2026-001', tempsCycleIdealSecondes: 30.0),
      (reference: 'OF-2026-002', tempsCycleIdealSecondes: 45.0),
      (reference: 'OF-2026-003', tempsCycleIdealSecondes: 60.0),
    ];

    final quarts = <({String poste, DateTime debutUtc, DateTime finUtc})>[];
    final arrets =
        <
          ({
            int quartIndex,
            TypeArret type,
            DateTime debutUtc,
            DateTime finUtc,
            String commentaire,
          })
        >[];
    final declarations =
        <
          ({
            int quartIndex,
            int ofIndex,
            int piecesProduites,
            int piecesRebutees,
            DateTime declareeLeUtc,
          })
        >[];

    // 30 jours se terminant après le changement d'heure (du 26 sept au 25 oct 2026),
    // à raison de 3 quarts par jour = 90 quarts par poste.
    final premierJour = DateTime.utc(2026, 9, 26, 4, 0);

    for (var p = 0; p < nombrePostes; p++) {
      final nomPoste = 'Poste ${p + 1}';
      for (var q = 0; q < quartsParPoste; q++) {
        final jourOffset = q ~/ 3;
        final typeQuart = q % 3; // 0: matin, 1: après-midi, 2: nuit
        final debut = premierJour.add(
          Duration(days: jourOffset, hours: typeQuart * 8),
        );
        // Nuit du 24 au 25 octobre 2026 : 20:00 UTC -> 05:00 UTC (540 min).
        final estNuitChangementHeure =
            debut.year == 2026 &&
            debut.month == 10 &&
            debut.day == 24 &&
            debut.hour == 20;
        final dureeMinutes = estNuitChangementHeure ? 540 : 480;
        final fin = debut.add(Duration(minutes: dureeMinutes));

        final quartIndex = quarts.length;
        quarts.add((poste: nomPoste, debutUtc: debut, finUtc: fin));

        // 1 pause + 1 ou 2 arrêts non planifiés (~2,5 arrêts/quart -> ~1 350 arrêts).
        arrets.add((
          quartIndex: quartIndex,
          type: TypeArret.pause,
          debutUtc: debut.add(const Duration(minutes: 120)),
          finUtc: debut.add(const Duration(minutes: 150)),
          commentaire:
              _commentairesPause[alea.nextInt(_commentairesPause.length)],
        ));
        arrets.add((
          quartIndex: quartIndex,
          type: TypeArret.panne,
          debutUtc: debut.add(const Duration(minutes: 200)),
          finUtc: debut.add(Duration(minutes: 215 + alea.nextInt(30))),
          commentaire:
              _commentairesPanne[alea.nextInt(_commentairesPanne.length)],
        ));
        if (alea.nextBool()) {
          arrets.add((
            quartIndex: quartIndex,
            type: TypeArret.changementSerie,
            debutUtc: debut.add(const Duration(minutes: 310)),
            finUtc: debut.add(Duration(minutes: 320 + alea.nextInt(15))),
            commentaire:
                _commentairesChangement[alea.nextInt(
                  _commentairesChangement.length,
                )],
          ));
        }

        // 3 déclarations par quart -> 1 620 déclarations (total ~2 970 lignes).
        for (var d = 0; d < 3; d++) {
          final ofIndex = alea.nextInt(ordresFabrication.length);
          final produites = 100 + alea.nextInt(120);
          final rebutees = alea.nextInt(8);
          declarations.add((
            quartIndex: quartIndex,
            ofIndex: ofIndex,
            piecesProduites: produites,
            piecesRebutees: rebutees,
            declareeLeUtc: debut.add(Duration(minutes: 140 * (d + 1))),
          ));
        }
      }
    }

    await _repository.insererJeuDemonstration(
      postes: postes,
      ordresFabrication: ordresFabrication,
      quarts: quarts,
      arrets: arrets,
      declarations: declarations,
    );
  }
}

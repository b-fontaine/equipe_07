# language: fr
Fonctionnalité: Consulter le TRS d'un poste pour un quart

  Scénario: quart de nuit du 24 au 25 octobre 2026 avec changement d'heure (540 minutes)
    Soit un quart de nuit du 24 au 25 octobre 2026 de 20:00 à 05:00 UTC avec 540 pièces produites sans rebut à 50 secondes par pièce
    Et j'ouvre l'écran du TRS
    Alors je vois le texte {'Temps d’ouverture : 540 min'}
    Et je vois le texte {'Disponibilité : 100,0 %'}
    Et je vois le texte {'Performance : 83,3 %'}
    Et je vois le texte {'Qualité : 100,0 %'}
    Et je vois le texte {'TRS : 83,3 %'}

  Scénario: quart sans déclaration affiche TRS non calculable sans erreur
    Soit un quart de 480 minutes sans aucun arrêt ni déclaration
    Et j'ouvre l'écran du TRS
    Alors je vois le texte {'Temps d’ouverture : 480 min'}
    Et je vois le texte {'TRS : Non calculable'}

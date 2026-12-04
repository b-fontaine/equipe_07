# language: fr
Fonctionnalité: Consulter la disponibilité d'un poste pour un quart

  Scénario: quart de 480 minutes avec pause, panne et changement de série
    Soit un quart de 480 minutes avec une pause de 30 minutes, une panne de 45 minutes et un changement de série de 15 minutes
    Et l'écran de disponibilité est ouvert
    Alors je vois le texte {'Temps requis : 450 min'}
    Et je vois le texte {'Temps de marche : 390 min'}
    Et je vois le texte {'Disponibilité : 86,7 %'}

  Scénario: panne dépassant la fin du quart tronquée
    Soit un quart du 6 octobre 2026 de 06:00 à 14:00 heure de Paris avec une panne de 13:30 à 14:30
    Et l'écran de disponibilité est ouvert
    Alors je vois le texte {'Temps requis : 480 min'}
    Et je vois le texte {'Temps de marche : 450 min'}
    Et je vois le texte {'Disponibilité : 93,8 %'}

  Scénario: quart de 480 minutes sans aucun arrêt
    Soit un quart de 480 minutes sans aucun arrêt
    Et l'écran de disponibilité est ouvert
    Alors je vois le texte {'Disponibilité : 100,0 %'}

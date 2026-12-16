# language: fr
Fonctionnalité: Consulter la performance et la qualité d'un quart

  Scénario: performance nominale et qualité d'un quart avec rebuts
    Soit un quart de {390} minutes de marche avec {702} pièces produites dont {18} rebutées à {30} secondes par pièce
    Quand j'ouvre l'écran de performance et qualité
    Alors je vois le texte {'Performance : 90,0 %'}
    Et je vois le texte {'Qualité : 97,4 %'}
    Et je vois le texte {'Plafond performance : non'}

  Scénario: performance plafonnée à 100 pour cent quand la cadence théorique dépasse le temps de marche
    Soit un quart de {390} minutes de marche avec {800} pièces produites dont {0} rebutées à {30} secondes par pièce
    Quand j'ouvre l'écran de performance et qualité
    Alors je vois le texte {'Performance : 100,0 %'}
    Et je vois le texte {'Qualité : 100,0 %'}
    Et je vois le texte {'Plafond performance : oui (plafonnée à 100 %)'}

  Scénario: qualité non calculable sans pièce produite
    Soit un quart de {480} minutes de marche avec {0} pièces produites dont {0} rebutées à {30} secondes par pièce
    Quand j'ouvre l'écran de performance et qualité
    Alors je vois le texte {'Performance : 0,0 %'}
    Et je vois le texte {'Qualité : Non calculable'}
    Et je vois le texte {'Plafond performance : non'}

# Scénario de démonstration — TRS de la ligne 4 (Équipe 7)

Ce scénario prépare la démonstration de la séance 4 dans Chrome (données 100 % fictives, aucun nom de personne).

## 1. Lancement à froid (depuis un clone propre)

```bash
flutter pub get --enforce-lockfile
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter analyze
flutter run -d chrome
```

> Si la base locale du navigateur contenait d’anciennes données d’essai, effacer les données du site dans Chrome (DevTools → *Application* → *Clear site data*) afin de rejouer le seed à froid.

## 2. Parcours de démonstration dans l’interface

1. **Vérification des données initiales (Story S4)** :
   - Au démarrage, la base est initialisée à graine fixe (`42`) avec 6 postes (`P1` à `P6`), 90 quarts par poste (`540` quarts) et ~2 970 déclarations et arrêts (commentaires génériques sans nom de personne).
2. **Séparation des rôles (`SelecteurDeRole` / `RequireRole`, Story S2)** :
   - Sélectionner le rôle **`Opérateur`** (`operateur`) dans la barre de titre.
   - Tenter une action réservée au responsable (ex. consultation des indicateurs réservés / suppression) : vérifier le message de refus (`AccesRefuse`), aucune donnée modifiée.
   - Basculer sur le rôle **`Responsable`** (`responsable`) : l’accès est autorisé.
3. **Disponibilité (règles 2 et 3)** :
   - Ouvrir l’écran **Disponibilité** et sélectionner un quart standard : vérifier la décomposition temps d’ouverture, pauses (exclues du temps requis), arrêts non planifiés et disponibilité affichée.
   - Montrer un quart avec arrêt chevauchant la fin du quart (tronqué à la borne du quart).
4. **Performance et qualité (règles 4 et 5)** :
   - Ouvrir l’écran **Performance & Qualité** : montrer le calcul à partir du temps de cycle idéal de l’OF, des pièces produites et rebutées, ainsi que le plafonnement à 100 % (`performance_plafonnee`).
5. **TRS complet et quart de nuit du changement d’heure (règles 1 et 6)** :
   - Ouvrir l’écran **TRS** et sélectionner le **quart de nuit du 24 au 25 octobre 2026** (`20:00` → `05:00` UTC).
   - Vérifier que le temps d’ouverture calculé depuis les horodatages UTC vaut **540 minutes** (et non 480) et que le TRS et sa décomposition s’affichent sans erreur.

## 3. Vérification de la version publiée (GitHub Pages)

- Build de publication vérifié localement :
  `flutter build web --release --base-href "/equipe_07/" --no-web-resources-cdn --web-content-hash`
- Contrôle en ligne : ouvrir l’URL GitHub Pages déployée par le workflow `.github/workflows/ci.yml` (`publication` sur `main`) et vérifier l’absence de requête vers `www.gstatic.com` dans l’onglet *Réseau* des outils de développement.

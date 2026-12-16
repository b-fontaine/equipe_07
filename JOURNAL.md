# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (04/12/2026)
- Où on en est : équipe n° 7, thème B (TRS de la ligne 4). Squelette en place avec la fonctionnalité d’exemple `jets`. PR #1 fusionnée (`docs: rôles équipe 7, journal et fiche de conformité`). Poste de `@S-Omer99` vérifié à froid : Flutter 3.50.1 (Dart 3.14.0), `flutter pub get --enforce-lockfile`, `build_runner` (86 fichiers générés), `drift_dev make-migrations`, `dart format` (46 fichiers, 0 modifié), `flutter analyze` (0 problème) et `flutter test` (108 tests passés) tous verts.
- Prochaine étape : vérifier le déclenchement du hook `.agents/hooks.json` dans Antigravity avec le dépôt ouvert comme espace de travail actif, choisir les 3 à 5 premières user stories dans `PROJET.md`, puis démarrer la story 4 (disponibilité) en TDD/BDD et préparer la migration `drift` vers la version 2.
- Commandes clés : `flutter pub get` · `dart run build_runner build --delete-conflicting-outputs` · `flutter test` · `flutter analyze` · `flutter run -d chrome`.
- Décisions : répartition des rôles validée dans `PROJET.md` et version 1 de `docs/fiche_conformite.md` rédigée (PR #1).
- Reste à faire :
  - Vérifier à froid le hook Antigravity (`.agents/hooks.json`) avec un essai bloqué sur `test/acceptance/essai.feature`.
  - Choisir et documenter les stories de départ dans `PROJET.md`.
  - Remplacer `jets` / passer la base `drift` en version 2 pour les tables du thème B et les rôles `responsable` / `operateur`.
  - Implémenter les stories du socle (`S1` à `S5`) et le jeu de démonstration (6 postes, 90 quarts/poste, quart de nuit du 24 au 25 octobre 2026).
  - En séance 4 : activer la CI complète (`docs/seance-4/ci.yml`), `.github/CODEOWNERS` et compléter la validation RSSI.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

- 04/12/2026 : Répartition des rôles de l’équipe n° 7 (`@maxp45160-pixel`, `@R3xio`, `@S-Omer99`) et rédaction de `docs/fiche_conformite.md` v1 via la PR #1.
- 04/12/2026 : Vérification complète à froid du squelette sur le poste `@S-Omer99` (Flutter 3.50.1 / Dart 3.14.0) : toutes les vérifications CI locales passent sans modification.

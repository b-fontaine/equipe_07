# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (16/12/2026)
- Où on en est : équipe n° 7, thème B (TRS de la ligne 4). PR #1 (rôles et fiche de conformité), PR #2 (journal initial et chemin relatif du hook), PR #3 (`disponibilite` + migration v2) et PR #4 (tables `postes`, `ordres_fabrication`, `declarations` + migration v3) fusionnées dans `main`. Harnais de séance 4 préparé : test d’architecture (`test/core/architecture_test.dart`), CI complète (`.github/workflows/ci.yml`) et `.github/CODEOWNERS` activés.
- Prochaine étape : prévenir l’enseignant du résultat du test hook, faire relire et fusionner la PR `feat/harnais-ci-seance4`, puis poursuivre les features `performance`/`qualite`/`trs`, le jeu de démonstration complet (6 postes, 90 quarts/poste, quart de nuit du 24 au 25 octobre 2026) et l’import CSV.
- Commandes clés : `flutter pub get --enforce-lockfile` · `dart run build_runner build --delete-conflicting-outputs` · `flutter test` · `flutter analyze` · `flutter build web --release --base-href "/equipe_07/" --no-web-resources-cdn --web-content-hash` · `flutter run -d chrome`.
- Décisions :
  - Répartition des rôles validée dans `PROJET.md` et `docs/fiche_conformite.md` v1 rédigée (PR #1).
  - Migration de la base `drift` en v2 (`quarts`, `arrets`) puis v3 (`postes`, `ordres_fabrication`, `declarations`).
  - Activation de la CI complète (séance 4 : couverture, `osv-scanner`, `gitleaks`, build web, GitHub Pages) et de `.github/CODEOWNERS` (`/test/acceptance/ @maxp45160-pixel @S-Omer99`).
- Reste à faire :
  - Prévenir l’enseignant concernant le hook Antigravity (noms d’outils `write_file`/`edit_file`/`read_file` vs `write_to_file`/`replace_file_content`/`view_file`).
  - Finaliser les stories du socle (`S1` à `S5`) et le retrait éventuel de `jets`.
  - Produire le jeu de démonstration (6 postes, 90 quarts/poste, ~3 000 déclarations et arrêts, quart de nuit du 24 au 25 octobre 2026 à 540 min) et le scénario de démonstration.
  - Compléter la validation RSSI dans `docs/fiche_conformite.md`.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

- 04/12/2026 : Répartition des rôles de l’équipe n° 7 (`@maxp45160-pixel`, `@R3xio`, `@S-Omer99`) et rédaction de `docs/fiche_conformite.md` v1 via la PR #1.
- 04/12/2026 : Vérification complète à froid du squelette sur le poste `@S-Omer99` (Flutter 3.50.1 / Dart 3.14.0) : toutes les vérifications CI locales passent sans modification.
- 04/12/2026 : Adaptation du chemin de `garde_fou_agent.dart` dans `.agents/hooks.json` (`../tool/garde_fou_agent.dart`) et fusion de la PR #3 (`disponibilite`, migration `drift` v2).
- 16/12/2026 : Fusion de la PR #4 (modèle `production`, migration `drift` v3), ajout du test d’architecture (`test/core/architecture_test.dart`) et activation de la CI complète + `CODEOWNERS` pour la séance 4.
- 16/12/2026 : Test en conditions réelles du hook `.agents/hooks.json` dans Antigravity (`test/acceptance/essai.feature`) : l’écriture via `write_file` n’a pas été bloquée (`essai.feature` supprimé sans commit), car `.agents/hooks.json` et `tool/garde_fou_agent.dart` ciblent `write_to_file`/`replace_file_content`/`view_file`. À remonter à l’enseignant.

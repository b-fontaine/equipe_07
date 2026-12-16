# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (16/12/2026)
- Où on en est : équipe n° 7, thème B (TRS de la ligne 4). PR #1 à #9 fusionnées dans `main` : rôles et fiche de conformité v1, `disponibilite` (v2), `production` (v3), `performance_qualite` (v4), `trs` (règles 1 et 6, quart de nuit 540 min), test d’architecture, CI complète (séance 4), `.github/CODEOWNERS` et support Antigravity 2.0 dans le garde-fou. Test à froid vert sur `main` (`flutter analyze` sans erreur, `159` tests passés, `flutter build web --no-web-resources-cdn` réussi). PR #10 (`feat/seed-demonstration`, S4) relue : audit croisé OK, correction `injection.dart` demandée avant fusion.
- Prochaine étape : fusionner la PR #10 après ajout de l’enregistrement `SeedRepository` / `GenererJeuDemonstration` dans `lib/core/di/injection.dart`, puis dérouler `docs/SCENARIO_DEMO.md` dans Chrome et vérifier la publication GitHub Pages.
- Commandes clés : `flutter pub get --enforce-lockfile` · `dart run build_runner build --delete-conflicting-outputs` · `flutter test` · `flutter analyze` · `flutter build web --release --base-href "/equipe_07/" --no-web-resources-cdn --web-content-hash` · `flutter run -d chrome`.
- Décisions :
  - Répartition des rôles validée dans `PROJET.md` et `docs/fiche_conformite.md` v1 rédigée (PR #1).
  - Migration de la base `drift` en v2 (`quarts`, `arrets`), v3 (`postes`, `ordres_fabrication`, `declarations`) puis v4 (`performance_qualite`).
  - Activation de la CI complète (séance 4 : couverture, `osv-scanner`, `gitleaks`, build web, GitHub Pages) et de `.github/CODEOWNERS` (`/test/acceptance/ @maxp45160-pixel @S-Omer99`).
  - Compatibilité du garde-fou étendue à `read_file`, `write_file` et `edit_file` (Antigravity 2.0) tout en conservant les règles Claude Code (`.claude/settings.json`).
  - Scénario de démonstration formalisé dans `docs/SCENARIO_DEMO.md`.
- Reste à faire :
  - Corriger l’injection DI sur la PR #10 (`feat/seed-demonstration`) et la fusionner.
  - Finaliser les stories restantes du socle (`S1` CRUD complet, `S5` import CSV) et le retrait éventuel de `jets`.
  - Re-tester le hook Antigravity en conditions réelles depuis `main` et valider le site publié sur GitHub Pages.
  - Compléter la validation RSSI dans `docs/fiche_conformite.md`.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

- 04/12/2026 : Répartition des rôles de l’équipe n° 7 (`@maxp45160-pixel`, `@R3xio`, `@S-Omer99`) et rédaction de `docs/fiche_conformite.md` v1 via la PR #1.
- 04/12/2026 : Vérification complète à froid du squelette sur le poste `@S-Omer99` (Flutter 3.50.1 / Dart 3.14.0) : toutes les vérifications CI locales passent sans modification.
- 04/12/2026 : Adaptation du chemin de `garde_fou_agent.dart` dans `.agents/hooks.json` (`../tool/garde_fou_agent.dart`) et fusion de la PR #3 (`disponibilite`, migration `drift` v2).
- 16/12/2026 : Fusion des PR #4 à #9 (`production` v3, `performance_qualite` v4, `trs`, test d’architecture, CI complète séance 4, `CODEOWNERS`, support `read_file`/`write_file`/`edit_file` dans le garde-fou).
- 16/12/2026 : Relecture de la PR #10 (`feat/seed-demonstration`) : jeu S4 conforme (6 postes, 90 quarts/poste, ~2 970 lignes, nuit du 24→25 oct 2026 à 540 min, aucun nom dans les commentaires) ; demande d’ajout de `SeedRepository` et `GenererJeuDemonstration` dans `lib/core/di/injection.dart` avant fusion.
- 16/12/2026 : Vérification à froid sur `main` (`flutter analyze` 0 erreur, `159` tests passés, `flutter build web --no-web-resources-cdn` vert) et ajout de `docs/SCENARIO_DEMO.md`.

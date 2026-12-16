// Tests d'architecture : vérifie l'isolation du domaine, les imports UI et les règles sur les unités.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final fichiersLib = _listerFichiersDart('lib');

  group('Isolation de la couche domain', () {
    final fichiersDomain = fichiersLib
        .where((f) => _cheminUnix(f).contains('/domain/'))
        .toList();

    test('il existe au moins un fichier dans domain/', () {
      expect(fichiersDomain, isNotEmpty);
    });

    test('domain n’importe ni data, ni presentation, ni Flutter, ni drift, ni get_it', () {
      const motifsInterdits = [
        '/data/',
        '/presentation/',
        'package:flutter/',
        'package:material_ui/',
        'package:drift/',
        'package:flutter_bloc/',
        'package:get_it/',
      ];

      for (final fichier in fichiersDomain) {
        final imports = _extraireImports(fichier);
        for (final ligne in imports) {
          for (final motif in motifsInterdits) {
            expect(
              ligne.contains(motif),
              isFalse,
              reason: '${_cheminUnix(fichier)} importe $motif ($ligne)',
            );
          }
        }
      }
    });

    test('domain n’appelle pas le localisateur sl<...>()', () {
      final motifSl = RegExp(r'\bsl\s*<');
      for (final fichier in fichiersDomain) {
        final contenu = fichier.readAsStringSync();
        expect(
          motifSl.hasMatch(contenu),
          isFalse,
          reason: '${_cheminUnix(fichier)} utilise sl<...>()',
        );
      }
    });
  });

  group('Isolation de la couche presentation', () {
    final fichiersStateManager = fichiersLib.where((f) {
      final chemin = _cheminUnix(f);
      return chemin.contains('/presentation/') &&
          (chemin.endsWith('_cubit.dart') || chemin.endsWith('_bloc.dart'));
    }).toList();

    test('un Cubit ou BLoC n’importe ni data/ ni repositories/', () {
      for (final fichier in fichiersStateManager) {
        final imports = _extraireImports(fichier);
        for (final ligne in imports) {
          expect(
            ligne.contains('/data/') || ligne.contains('/repositories/'),
            isFalse,
            reason:
                '${_cheminUnix(fichier)} doit passer par des cas d’usage ($ligne)',
          );
        }
      }
    });
  });

  group('Conventions UI et unités métier', () {
    test('aucun fichier lib/ n’importe package:flutter/material.dart', () {
      for (final fichier in fichiersLib) {
        final imports = _extraireImports(fichier);
        for (final ligne in imports) {
          expect(
            ligne.contains('package:flutter/material.dart'),
            isFalse,
            reason:
                '${_cheminUnix(fichier)} doit importer package:material_ui/material_ui.dart',
          );
        }
      }
    });

    test('les règles métier ne codent pas en dur la constante 480 minutes', () {
      final fichiersRegles = fichiersLib
          .where((f) => _cheminUnix(f).contains('/domain/regles/'))
          .toList();
      final constante480 = RegExp(r'\b480\b');

      for (final fichier in fichiersRegles) {
        final sansCommentaires = _retirerCommentaires(
          fichier.readAsStringSync(),
        );
        expect(
          constante480.hasMatch(sansCommentaires),
          isFalse,
          reason:
              '${_cheminUnix(fichier)} ne doit pas contenir la constante 480',
        );
      }
    });
  });
}

List<File> _listerFichiersDart(String dossier) {
  final racine = Directory(dossier);
  if (!racine.existsSync()) return const [];
  return racine
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      .toList();
}

String _cheminUnix(File fichier) => fichier.path.replaceAll('\\', '/');

List<String> _extraireImports(File fichier) {
  return fichier
      .readAsLinesSync()
      .map((l) => l.trim())
      .where((l) => l.startsWith('import '))
      .toList();
}

String _retirerCommentaires(String source) {
  return source
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//.*'), '');
}

// Écran de consultation de la disponibilité d'un poste pour un quart.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/selecteur_de_role.dart';
import '../../performance_qualite/presentation/performance_qualite_page.dart';
import '../domain/entities/quart.dart';
import '../domain/entities/resultat_disponibilite.dart';
import 'disponibilite_cubit.dart';
import 'disponibilite_state.dart';

class DisponibilitePage extends StatelessWidget {
  const DisponibilitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disponibilité'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocBuilder<DisponibiliteCubit, DisponibiliteState>(
        builder: (context, state) => switch (state) {
          DisponibiliteChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          DisponibiliteErreur(:final message) => Center(child: Text(message)),
          DisponibilitePret() => _Contenu(state),
        },
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final DisponibilitePret state;

  @override
  Widget build(BuildContext context) {
    if (state.quarts.isEmpty) {
      return const Center(child: Text('Aucun quart enregistré.'));
    }

    final resultat = state.resultat;
    return Padding(
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PerformanceQualitePage(),
              ),
            ),
            child: const Text('Performance & Qualité'),
          ),
          const SizedBox(height: 12),
          Text('Quarts', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final quart in state.quarts)
                ChoiceChip(
                  label: Text(_libelleQuart(quart)),
                  selected: state.quartSelectionne?.id == quart.id,
                  onSelected: (_) => context
                      .read<DisponibiliteCubit>()
                      .selectionnerQuart(quart),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (resultat != null) _CarteResultat(resultat),
        ],
      ),
    );
  }

  String _libelleQuart(Quart quart) {
    final debut = quart.debutUtc.toLocal();
    final fin = quart.finUtc.toLocal();
    final hhmmDebut =
        '${debut.hour.toString().padLeft(2, '0')}:${debut.minute.toString().padLeft(2, '0')}';
    final hhmmFin =
        '${fin.hour.toString().padLeft(2, '0')}:${fin.minute.toString().padLeft(2, '0')}';
    return '${quart.poste} ($hhmmDebut–$hhmmFin)';
  }
}

class _CarteResultat extends StatelessWidget {
  const _CarteResultat(this.resultat);

  final ResultatDisponibilite resultat;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'Disponibilité : ${resultat.disponibiliteFormatee}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Temps d’ouverture : ${resultat.tempsOuvertureMinutes} min'),
            Text('Temps requis : ${resultat.tempsRequisMinutes} min'),
            Text('Temps de marche : ${resultat.tempsMarcheMinutes} min'),
          ],
        ),
      ),
    );
  }
}

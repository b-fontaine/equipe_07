// Écran de consultation du TRS d'un poste pour un quart avec sa décomposition.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/selecteur_de_role.dart';
import '../../disponibilite/domain/entities/quart.dart';
import '../domain/entities/resultat_trs.dart';
import 'trs_cubit.dart';
import 'trs_state.dart';

class TrsPage extends StatelessWidget {
  const TrsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TRS'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocBuilder<TrsCubit, TrsState>(
        builder: (context, state) => switch (state) {
          TrsChargement() => const Center(child: CircularProgressIndicator()),
          TrsErreur(:final message) => Center(child: Text(message)),
          TrsPret() => _Contenu(state),
        },
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final TrsPret state;

  @override
  Widget build(BuildContext context) {
    if (state.quarts.isEmpty) {
      return const Center(child: Text('Aucun quart enregistré.'));
    }

    final resultat = state.resultat;
    return Padding(
      padding: const .all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .start,
          children: [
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
                    onSelected: (_) =>
                        context.read<TrsCubit>().selectionnerQuart(quart),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (resultat != null) _CarteResultatTrs(resultat),
          ],
        ),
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

class _CarteResultatTrs extends StatelessWidget {
  const _CarteResultatTrs(this.resultat);

  final ResultatTrs resultat;

  @override
  Widget build(BuildContext context) {
    final disp = resultat.disponibilite;
    final pq = resultat.performanceQualite;
    return Card(
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'TRS : ${resultat.trsFormate}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Temps d’ouverture : ${disp.tempsOuvertureMinutes} min'),
            Text('Temps requis : ${disp.tempsRequisMinutes} min'),
            Text('Temps de marche : ${disp.tempsMarcheMinutes} min'),
            const Divider(height: 24),
            Text('Disponibilité : ${disp.disponibiliteFormatee}'),
            Text('Performance : ${pq.performanceFormatee}'),
            if (pq.performancePlafonnee)
              const Text('Performance plafonnée : oui'),
            Text('Qualité : ${pq.qualiteFormatee}'),
          ],
        ),
      ),
    );
  }
}

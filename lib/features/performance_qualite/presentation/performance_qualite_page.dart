// Écran de consultation de la performance et de la qualité d'un quart (règles 4 et 5).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/roles/role.dart';
import '../../../core/presentation/role_cubit.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../disponibilite/domain/entities/quart.dart';
import '../domain/entities/resultat_performance_qualite.dart';
import 'performance_qualite_cubit.dart';
import 'performance_qualite_state.dart';

class PerformanceQualitePage extends StatelessWidget {
  const PerformanceQualitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance et qualité'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocListener<RoleCubit, Role>(
        listener: (context, _) =>
            context.read<PerformanceQualiteCubit>().charger(),
        child: BlocBuilder<PerformanceQualiteCubit, PerformanceQualiteState>(
          builder: (context, state) => switch (state) {
            PerformanceQualiteChargement() => const Center(
              child: CircularProgressIndicator(),
            ),
            PerformanceQualiteRefusee(:final message) => Center(
              child: Padding(
                padding: const .all(16),
                child: Text(
                  '$message Sélectionnez le rôle Responsable ci-dessus pour consulter les indicateurs.',
                  textAlign: .center,
                ),
              ),
            ),
            PerformanceQualiteErreur(:final message) => Center(
              child: Text(message),
            ),
            PerformanceQualitePret() => _Contenu(state),
          },
        ),
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final PerformanceQualitePret state;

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
                      .read<PerformanceQualiteCubit>()
                      .selectionnerQuart(quart),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (resultat != null) _CarteResultat(resultat),
          const SizedBox(height: 16),
          Text(
            'Déclarations (${state.declarations.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: state.declarations.isEmpty
                ? const Text('Aucune déclaration enregistrée sur ce quart.')
                : ListView(
                    children: [
                      for (final declaration in state.declarations)
                        ListTile(
                          title: Text(
                            '${declaration.ordreReference} · ${declaration.piecesProduites} produites (${declaration.piecesRebutees} rebuts)',
                          ),
                          subtitle: Text(
                            'Temps de cycle idéal : ${declaration.tempsCycleIdealSecondes.toStringAsFixed(1)} s/pièce',
                          ),
                        ),
                    ],
                  ),
          ),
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

  final ResultatPerformanceQualite resultat;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'Performance : ${resultat.performanceFormatee}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Qualité : ${resultat.qualiteFormatee}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Plafond performance : ${resultat.plafondLibelle}'),
            Text('Temps de marche : ${resultat.tempsMarcheMinutes} min'),
            Text(
              'Pièces produites : ${resultat.totalPiecesProduites} · Bonnes : ${resultat.totalPiecesBonnes} · Rebuts : ${resultat.totalPiecesRebutees}',
            ),
          ],
        ),
      ),
    );
  }
}

// Annuaire get_it : seul endroit où l'on enregistre les pièces de l'application.
import 'package:get_it/get_it.dart';

import '../../features/disponibilite/data/disponibilite_repository_drift.dart';
import '../../features/disponibilite/domain/repositories/disponibilite_repository.dart';
import '../../features/disponibilite/domain/usecases/consulter_disponibilite.dart';
import '../../features/disponibilite/domain/usecases/initialiser_quarts_exemple.dart';
import '../../features/disponibilite/domain/usecases/lister_quarts.dart';
import '../../features/disponibilite/presentation/disponibilite_cubit.dart';
import '../../features/jets/data/jets_repository_drift.dart';
import '../../features/jets/data/source_de_hasard_aleatoire.dart';
import '../../features/jets/domain/repositories/jets_repository.dart';
import '../../features/jets/domain/services/source_de_hasard.dart';
import '../../features/jets/domain/usecases/lancer_un_de.dart';
import '../../features/jets/domain/usecases/lire_historique.dart';
import '../../features/jets/domain/usecases/vider_historique.dart';
import '../../features/jets/presentation/jets_cubit.dart';
import '../../features/performance_qualite/data/performance_qualite_repository_drift.dart';
import '../../features/performance_qualite/domain/repositories/performance_qualite_repository.dart';
import '../../features/performance_qualite/domain/usecases/consulter_performance_qualite.dart';
import '../../features/performance_qualite/domain/usecases/initialiser_performance_exemple.dart';
import '../../features/performance_qualite/presentation/performance_qualite_cubit.dart';
import '../../features/production/data/seed_repository_drift.dart';
import '../../features/production/domain/repositories/seed_repository.dart';
import '../../features/production/domain/usecases/generer_jeu_demonstration.dart';
import '../../features/trs/domain/usecases/consulter_trs.dart';
import '../../features/trs/presentation/trs_cubit.dart';
import '../data/base_de_donnees.dart';
import '../data/horloge_systeme.dart';
import '../domain/roles/utilisateur_courant.dart';
import '../domain/services/horloge.dart';
import '../presentation/role_cubit.dart';

final sl = GetIt.instance;

/// Enregistre toutes les pièces. Les tests peuvent fournir leur base et leur hasard.
void configurerDependances({BaseDeDonnees? base, SourceDeHasard? hasard}) {
  // Commun : base de données, horloge et utilisateur courant simulé.
  sl.registerLazySingleton<BaseDeDonnees>(
    () => base ?? BaseDeDonnees(),
    dispose: (b) => b.close(),
  );
  sl.registerLazySingleton<Horloge>(HorlogeSysteme.new);
  sl.registerLazySingleton<UtilisateurCourantSimule>(
    UtilisateurCourantSimule.new,
  );
  // Le même objet, vu sous son contrat : le domaine ne connaît que UtilisateurCourant.
  sl.registerLazySingleton<UtilisateurCourant>(
    sl.get<UtilisateurCourantSimule>,
  );
  sl.registerFactory<RoleCubit>(() => RoleCubit(sl()));

  // Feature jets : data, puis domain, puis presentation.
  sl.registerLazySingleton<SourceDeHasard>(
    () => hasard ?? SourceDeHasardAleatoire(),
  );
  sl.registerLazySingleton<JetsRepository>(() => JetsRepositoryDrift(sl()));
  sl.registerFactory<LancerUnDe>(() => LancerUnDe(sl(), sl(), sl()));
  sl.registerFactory<LireHistorique>(() => LireHistorique(sl()));
  sl.registerFactory<ViderHistorique>(() => ViderHistorique(sl(), sl()));
  sl.registerFactory<JetsCubit>(
    () => JetsCubit(
      lancerUnDe: sl(),
      lireHistorique: sl(),
      viderHistorique: sl(),
    ),
  );

  // Feature disponibilite : data, puis domain, puis presentation.
  sl.registerLazySingleton<DisponibiliteRepository>(
    () => DisponibiliteRepositoryDrift(sl()),
  );
  sl.registerFactory<ListerQuarts>(() => ListerQuarts(sl()));
  sl.registerFactory<ConsulterDisponibilite>(
    () => ConsulterDisponibilite(sl()),
  );
  sl.registerFactory<InitialiserQuartsExemple>(
    () => InitialiserQuartsExemple(sl()),
  );
  sl.registerFactory<DisponibiliteCubit>(
    () => DisponibiliteCubit(listerQuarts: sl(), consulterDisponibilite: sl()),
  );

  // Feature performance_qualite : data, puis domain, puis presentation.
  sl.registerLazySingleton<PerformanceQualiteRepository>(
    () => PerformanceQualiteRepositoryDrift(sl()),
  );
  sl.registerFactory<ConsulterPerformanceQualite>(
    () => ConsulterPerformanceQualite(sl(), sl(), sl()),
  );
  sl.registerFactory<InitialiserPerformanceExemple>(
    () => InitialiserPerformanceExemple(sl(), sl()),
  );
  sl.registerFactory<PerformanceQualiteCubit>(
    () => PerformanceQualiteCubit(
      listerQuarts: sl(),
      consulterPerformanceQualite: sl(),
    ),
  );

  // Feature trs : domain, puis presentation.
  sl.registerFactory<ConsulterTrs>(() => ConsulterTrs(sl(), sl()));
  sl.registerFactory<TrsCubit>(
    () => TrsCubit(listerQuarts: sl(), consulterTrs: sl()),
  );

  // Feature production : seed du jeu de démonstration (Story S4).
  sl.registerLazySingleton<SeedRepository>(() => SeedRepositoryDrift(sl()));
  sl.registerFactory<GenererJeuDemonstration>(
    () => GenererJeuDemonstration(sl()),
  );
}

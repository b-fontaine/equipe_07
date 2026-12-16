// Point d'entrée : configure l'injection de dépendances, puis lance l'interface.
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'features/disponibilite/domain/usecases/initialiser_quarts_exemple.dart';
import 'features/performance_qualite/domain/usecases/initialiser_performance_exemple.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurerDependances();
  await sl<InitialiserQuartsExemple>()();
  await sl<InitialiserPerformanceExemple>()();
  runApp(const App());
}

// Point d'entrée : configure l'injection de dépendances, puis lance l'interface.
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'features/production/domain/usecases/generer_jeu_demonstration.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurerDependances();
  await sl<GenererJeuDemonstration>()();
  runApp(const App());
}

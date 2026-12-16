// Cas d'usage : lister les quarts enregistrés.
import '../entities/quart.dart';
import '../repositories/disponibilite_repository.dart';

class ListerQuarts {
  const ListerQuarts(this._repository);

  final DisponibiliteRepository _repository;

  Future<List<Quart>> call() => _repository.listerQuarts();
}

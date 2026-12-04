// Entité métier représentant un quart de travail sur un poste (horodatages en UTC).
import 'package:equatable/equatable.dart';

class Quart extends Equatable {
  const Quart({
    required this.id,
    required this.poste,
    required this.debutUtc,
    required this.finUtc,
  });

  final int id;
  final String poste;
  final DateTime debutUtc;
  final DateTime finUtc;

  @override
  List<Object?> get props => [id, poste, debutUtc, finUtc];
}

// Entité métier représentant un ordre de fabrication (OF) avec son temps de cycle idéal.
import 'package:equatable/equatable.dart';

class OrdreFabrication extends Equatable {
  const OrdreFabrication({
    required this.id,
    required this.reference,
    required this.tempsCycleIdealSecondes,
  });

  final int id;
  final String reference;
  final double tempsCycleIdealSecondes;

  @override
  List<Object?> get props => [id, reference, tempsCycleIdealSecondes];
}

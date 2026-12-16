// Entité métier représentant une déclaration de production sur un quart et un OF.
import 'package:equatable/equatable.dart';

class DeclarationProduction extends Equatable {
  const DeclarationProduction({
    required this.id,
    required this.quartId,
    required this.ordreFabricationId,
    required this.ordreReference,
    required this.tempsCycleIdealSecondes,
    required this.piecesProduites,
    required this.piecesRebutees,
    required this.declareeLeUtc,
  });

  final int id;
  final int quartId;
  final int ordreFabricationId;
  final String ordreReference;
  final double tempsCycleIdealSecondes;
  final int piecesProduites;
  final int piecesRebutees;
  final DateTime declareeLeUtc;

  int get piecesBonnes => piecesProduites - piecesRebutees;

  @override
  List<Object?> get props => [
    id,
    quartId,
    ordreFabricationId,
    ordreReference,
    tempsCycleIdealSecondes,
    piecesProduites,
    piecesRebutees,
    declareeLeUtc,
  ];
}

// Les deux rôles du thème TRS (remplacent les rôles de démonstration).

enum Role {
  responsable('Responsable'),
  operateur('Opérateur');

  const Role(this.libelle);

  /// Nom affiché à l'écran.
  final String libelle;
}

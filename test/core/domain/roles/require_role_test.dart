// Tests de la garde RequireRole, dont le test de refus exigé pour chaque action protégée.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';

void main() {
  const reserveAuResponsable = RequireRole({Role.responsable});

  test('refuse l’accès à un opérateur', () {
    final operateur = UtilisateurCourantSimule(role: Role.operateur);

    expect(reserveAuResponsable.autorise(operateur), isFalse);
    expect(
      () => reserveAuResponsable.verifier(operateur),
      throwsA(
        isA<AccesRefuse>().having((e) => e.role, 'rôle refusé', Role.operateur),
      ),
    );
  });

  test('autorise l’accès au responsable', () {
    final responsable = UtilisateurCourantSimule(role: Role.responsable);

    expect(reserveAuResponsable.autorise(responsable), isTrue);
    expect(() => reserveAuResponsable.verifier(responsable), returnsNormally);
  });
}

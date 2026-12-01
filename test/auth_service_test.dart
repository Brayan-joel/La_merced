import "package:flutter_test/flutter_test.dart";
import "package:memoria_illalo/services/auth_service.dart";

void main() {
  group("Firestore user mapping", () {
    test("recognizes the Spanish administrator fields", () {
      final user = SessionUser.fromMap(
        "9iMrMPODB5STZLKzsgBu399E1kf2c",
        {
          "uid": "9iMrMPODB5STZLKzsgBu399E1kf2c",
          "correo": "admin@example.com",
          "rol": "administrador",
          "aprobado": true,
          "estado": "ACTIVO",
        },
      );

      expect(user.isAdmin, isTrue);
      expect(user.email, "admin@example.com");
    });

    test("keeps an unapproved normal account out of the admin role", () {
      final user = RegisteredUser.fromMap("normal-user", {
        "correo": "user@example.com",
        "rol": "usuario",
        "aprobado": false,
        "estado": "PENDIENTE",
      });

      expect(user.role, UserRole.reader);
      expect(user.status, AccountStatus.pending);
    });
  });
}

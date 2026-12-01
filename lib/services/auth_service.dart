import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";

enum UserRole {
  reader("Usuario", "usuario"),
  editor("Editor", "editor"),
  admin("Administrador", "administrador");

  const UserRole(this.label, this.value);

  final String label;
  final String value;

  static UserRole fromValue(Object? value) {
    final normalized = value?.toString().trim().toLowerCase();
    return switch (normalized) {
      "administrador" || "admin" => UserRole.admin,
      "editor" => UserRole.editor,
      "usuario" || "lector" || "reader" => UserRole.reader,
      _ => UserRole.reader,
    };
  }
}

enum AccountStatus {
  pending("Pendiente", "pending"),
  approved("Aprobado", "approved"),
  rejected("Rechazado", "rejected"),
  disabled("Deshabilitado", "disabled");

  const AccountStatus(this.label, this.value);

  final String label;
  final String value;

  String get firestoreState => switch (this) {
        AccountStatus.pending => "PENDIENTE",
        AccountStatus.approved => "ACTIVO",
        AccountStatus.rejected => "RECHAZADO",
        AccountStatus.disabled => "INACTIVO",
      };

  static AccountStatus fromMap(Map<String, dynamic> data) {
    final state = data["estado"]?.toString().trim().toUpperCase();
    switch (state) {
      case "ACTIVO":
        return data["aprobado"] == true
            ? AccountStatus.approved
            : AccountStatus.pending;
      case "RECHAZADO":
        return AccountStatus.rejected;
      case "INACTIVO":
      case "DESHABILITADO":
        return AccountStatus.disabled;
      case "PENDIENTE":
        return AccountStatus.pending;
    }

    return data["aprobado"] == true
        ? AccountStatus.approved
        : AccountStatus.pending;
  }
}

class SessionUser {
  final String uid;
  final String email;
  final String username;
  final String nombre;
  final UserRole role;

  const SessionUser({
    required this.uid,
    required this.email,
    required this.username,
    required this.nombre,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get canEditAdjudicatarios =>
      role == UserRole.admin || role == UserRole.editor;

  factory SessionUser.fromMap(String uid, Map<String, dynamic> data) {
    return SessionUser(
      uid: uid,
      email: data["correo"] as String? ?? "",
      username: data["username"] as String? ?? "",
      nombre: data["nombre"] as String? ?? "",
      role: UserRole.fromValue(data["rol"]),
    );
  }
}

class RegisteredUser {
  final String uid;
  final String email;
  final String username;
  final String nombre;
  final String cedula;
  final String motivo;
  final UserRole role;
  final AccountStatus status;

  const RegisteredUser({
    required this.uid,
    required this.email,
    required this.username,
    required this.nombre,
    required this.cedula,
    required this.motivo,
    required this.role,
    required this.status,
  });

  factory RegisteredUser.fromMap(String uid, Map<String, dynamic> data) {
    return RegisteredUser(
      uid: uid,
      email: data["correo"] as String? ?? "",
      username: data["username"] as String? ?? "",
      nombre: data["nombre"] as String? ?? "",
      cedula: data["cedula"] as String? ?? "",
      motivo: data["motivo"] as String? ?? "",
      role: UserRole.fromValue(data["rol"]),
      status: AccountStatus.fromMap(data),
    );
  }
}

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection("usuarios");

  static Future<void> register({
    required String nombre,
    required String cedula,
    required String email,
    required String username,
    required String password,
    required String motivo,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    final usernameRef = _db.collection("usernames").doc(normalizedUsername);
    final usernameSnapshot = await usernameRef.get();
    if (usernameSnapshot.exists) {
      throw const AuthServiceException("username-already-in-use");
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final uid = credential.user!.uid;
    final batch = _db.batch()
      ..set(_users.doc(uid), {
        "uid": uid,
        "nombre": nombre.trim(),
        "cedula": cedula.trim(),
        "correo": normalizedEmail,
        "username": normalizedUsername,
        "motivo": motivo.trim(),
        "rol": UserRole.reader.value,
        "aprobado": false,
        "estado": AccountStatus.pending.firestoreState,
        "expedientes_autorizados": <String>[],
        "creado_por": "REGISTRO_APP",
        "creado_en": FieldValue.serverTimestamp(),
        "actualizado_en": FieldValue.serverTimestamp(),
      })
      ..set(usernameRef, {"uid": uid});

    try {
      await batch.commit();
      await _auth.signOut();
    } on FirebaseException {
      await credential.user?.delete();
      rethrow;
    }
  }

  static Future<SessionUser> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final userSnapshot = await _users.doc(credential.user!.uid).get();
    final data = userSnapshot.data();

    if (data == null) {
      await _auth.signOut();
      throw const AuthServiceException("profile-not-found");
    }

    final status = AccountStatus.fromMap(data);
    if (status != AccountStatus.approved) {
      await _auth.signOut();
      throw AuthServiceException("account-${status.value}");
    }

    return SessionUser.fromMap(userSnapshot.id, data);
  }

  static Stream<List<RegisteredUser>> watchUsers() {
    return _users.orderBy("actualizado_en", descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => RegisteredUser.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Future<void> updateUserAccess({
    required RegisteredUser user,
    required UserRole role,
    required AccountStatus status,
  }) {
    return _users.doc(user.uid).update({
      "rol": role.value,
      "aprobado": status == AccountStatus.approved,
      "estado": status.firestoreState,
      "actualizado_en": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> logout() => _auth.signOut();
}

class AuthServiceException implements Exception {
  final String code;

  const AuthServiceException(this.code);
}

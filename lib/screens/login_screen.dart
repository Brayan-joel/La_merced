import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

import "../services/auth_service.dart";
import "../theme/app_theme.dart";
import "register_screen.dart";
import "shell_screen.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;
  bool passwordVisible = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await AuthService.login(email.text, password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ShellScreen(user: result)),
      );
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          error = switch (exception.code) {
            "invalid-credential" || "wrong-password" || "user-not-found" =>
              "Correo o contraseña incorrectos.",
            "too-many-requests" =>
              "Demasiados intentos. Espera un momento e inténtalo de nuevo.",
            _ => "No se pudo iniciar sesión: ${exception.message ?? exception.code}",
          };
        });
      }
    } on AuthServiceException catch (exception) {
      if (mounted) {
        setState(() {
          error = switch (exception.code) {
            "account-pending" =>
              "Tu solicitud está pendiente de aprobación por el administrador.",
            "account-disabled" =>
              "Esta cuenta está deshabilitada. Contacta al administrador.",
            "account-rejected" =>
              "La solicitud de acceso fue rechazada. Contacta al administrador.",
            "profile-not-found" =>
              "No se encontró el perfil de esta cuenta. Contacta al administrador.",
            _ => "No se pudo validar el acceso de esta cuenta.",
          };
        });
      }
    } on FirebaseException catch (exception) {
      if (mounted) {
        setState(
          () => error =
              "No se pudo consultar la cuenta. Verifica tu conexión e inténtalo otra vez. (${exception.code})",
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, Color(0xFF927552), AppColors.olive],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.landscape_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Memoria de Illaló",
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Sistema de Archivo Histórico · IERAC 1988",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 28),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      color: AppColors.card,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                            color: AppColors.primary,
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Inicio de Sesión",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Acceso solo para usuarios registrados",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  decoration: const InputDecoration(
                                    labelText: "Correo electrónico",
                                    hintText: "correo@ejemplo.com",
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                TextField(
                                  controller: password,
                                  obscureText: !passwordVisible,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onSubmitted: (_) => loading ? null : submit(),
                                  decoration: InputDecoration(
                                    labelText: "Contraseña",
                                    prefixIcon:
                                        const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: passwordVisible
                                          ? "Ocultar contraseña"
                                          : "Mostrar contraseña",
                                      onPressed: () => setState(
                                        () => passwordVisible =
                                            !passwordVisible,
                                      ),
                                      icon: Icon(
                                        passwordVisible
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                                if (error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    error!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: loading ? null : submit,
                                    child: Text(
                                      loading
                                          ? "Ingresando..."
                                          : "Ingresar al Sistema",
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RegisterScreen(),
                                    ),
                                  ),
                                  child: const Text(
                                    "¿No tienes una cuenta? Regístrate aquí",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Patrimonio Histórico de La Merced\n"
                      "Reforma Agraria · Comunidades de Ilaló",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

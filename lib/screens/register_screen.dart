import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

import "../services/auth_service.dart";
import "../theme/app_theme.dart";
import "login_screen.dart";

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final nombre = TextEditingController();
  final cedula = TextEditingController();
  final correo = TextEditingController();
  final usuario = TextEditingController();
  final contrasena = TextEditingController();
  final confirmarContrasena = TextEditingController();
  final motivo = TextEditingController();
  bool sending = false;
  bool sent = false;
  bool passwordVisible = false;
  String? error;

  @override
  void dispose() {
    nombre.dispose();
    cedula.dispose();
    correo.dispose();
    usuario.dispose();
    contrasena.dispose();
    confirmarContrasena.dispose();
    motivo.dispose();
    super.dispose();
  }

  String? requiredValue(String? value) {
    if (value == null || value.trim().isEmpty) return "Este campo es requerido.";
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      sending = true;
      error = null;
    });

    try {
      await AuthService.register(
        nombre: nombre.text,
        cedula: cedula.text,
        email: correo.text,
        username: usuario.text,
        password: contrasena.text,
        motivo: motivo.text,
      );
      if (mounted) setState(() => sent = true);
    } on AuthServiceException catch (exception) {
      if (mounted) {
        setState(() {
          error = exception.code == "username-already-in-use"
              ? "Ese nombre de usuario ya está registrado."
              : "No se pudo completar el registro (${exception.code}).";
        });
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          error = switch (exception.code) {
            "email-already-in-use" => "Ese correo ya tiene una cuenta.",
            "weak-password" => "La contraseña es demasiado débil.",
            "invalid-email" => "El correo electrónico no es válido.",
            _ => "No se pudo crear la cuenta: "
                "${exception.message ?? exception.code}",
          };
        });
      }
    } on FirebaseException catch (exception) {
      if (mounted) {
        setState(() {
          error = "No se pudo guardar la solicitud en Firebase "
              "(${exception.code}). Verifica la conexión y las reglas.";
        });
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Solicitud de acceso")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: sent ? _successView(context) : _formView(context),
          ),
        ),
      ),
    );
  }

  Widget _successView(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.mark_email_read_outlined,
          size: 70,
          color: AppColors.olive,
        ),
        const SizedBox(height: 16),
        Text(
          "Solicitud enviada",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          "El administrador revisará tus datos y asignará los permisos "
          "correspondientes. Podrás ingresar cuando tu cuenta sea aprobada.",
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
          ),
          child: const Text("Volver al inicio de sesión"),
        ),
      ],
    );
  }

  Widget _formView(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Únete al archivo comunitario",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            "Completa tus datos. La cuenta quedará pendiente hasta que "
            "el administrador revise la solicitud.",
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: nombre,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: requiredValue,
            decoration: const InputDecoration(
              labelText: "Nombre completo *",
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: cedula,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            maxLength: 10,
            validator: (value) {
              if (value == null || !RegExp(r"^\d{10}$").hasMatch(value)) {
                return "Ingresa los 10 dígitos de tu cédula, sin guiones.";
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: "Número de cédula *",
              hintText: "1234567890",
              prefixIcon: Icon(Icons.credit_card_outlined),
              counterText: "",
              helperText: "10 dígitos sin espacios ni guiones",
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: correo,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final email = value?.trim() ?? "";
              if (!RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(email)) {
                return "Ingresa un correo electrónico válido.";
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: "Correo electrónico *",
              hintText: "correo@ejemplo.com",
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            "DATOS DE ACCESO",
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: usuario,
            textInputAction: TextInputAction.next,
            validator: (value) {
              final username = value?.trim() ?? "";
              if (!RegExp(r"^[a-zA-Z0-9_]{4,24}$").hasMatch(username)) {
                return "Usa de 4 a 24 letras, números o guion bajo.";
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: "Nombre de usuario *",
              hintText: "usuario123",
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: contrasena,
            obscureText: !passwordVisible,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.length < 6) {
                return "La contraseña debe tener al menos 6 caracteres.";
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: "Contraseña *",
              hintText: "Mínimo 6 caracteres",
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: passwordVisible
                    ? "Ocultar contraseña"
                    : "Mostrar contraseña",
                onPressed: () => setState(
                  () => passwordVisible = !passwordVisible,
                ),
                icon: Icon(
                  passwordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: confirmarContrasena,
            obscureText: !passwordVisible,
            textInputAction: TextInputAction.next,
            validator: (value) => value != contrasena.text
                ? "Las contraseñas no coinciden."
                : null,
            decoration: const InputDecoration(
              labelText: "Confirmar contraseña *",
              hintText: "Repite tu contraseña",
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: motivo,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              if (value == null || value.trim().length < 15) {
                return "Cuéntanos un poco más (mínimo 15 caracteres).";
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: "¿Por qué deseas acceder a este sistema? *",
              hintText:
                  "Ejemplo: Soy descendiente de una familia de La Merced "
                  "y quiero conocer la historia de mis ancestros...",
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(
              error!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.olive,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: sending ? null : submit,
            child: Text(
              sending ? "Enviando solicitud..." : "Enviar solicitud de registro",
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("¿Ya tienes una cuenta? Inicia sesión aquí"),
          ),
        ],
      ),
    );
  }
}

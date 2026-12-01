import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";
import "firebase_options.dart";
import "screens/login_screen.dart";
import "theme/app_theme.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MemoriaIllaloApp());
}

class MemoriaIllaloApp extends StatelessWidget {
  const MemoriaIllaloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Memoria de Illaló",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(
        textTheme: GoogleFonts.dmSansTextTheme(AppTheme.light.textTheme),
      ),
      home: const LoginScreen(),
    );
  }
}

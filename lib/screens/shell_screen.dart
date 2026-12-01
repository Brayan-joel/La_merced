import "package:flutter/material.dart";
import "../services/auth_service.dart";
import "login_screen.dart";
import "home_screen.dart";
import "adjudicatarios_screen.dart";
import "mapa_screen.dart";
import "oraculo_screen.dart";
import "admin_screen.dart";

class ShellScreen extends StatefulWidget {
  final SessionUser user;
  const ShellScreen({super.key, required this.user});
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int index = 0;

  void go(int value) => setState(() => index = value);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(isAdmin: widget.user.isAdmin, onNavigate: go),
      const AdjudicatariosScreen(),
      const MapaScreen(),
      const OraculoScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Memoria de Illaló",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text("Reforma Agraria · La Merced",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400)),
            ]),
        actions: [
          if (widget.user.canEditAdjudicatarios)
            IconButton(
              tooltip: widget.user.isAdmin
                  ? "Administración"
                  : "Gestión de adjudicatarios",
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminScreen(user: widget.user),
                ),
              ),
            ),
          IconButton(
              tooltip: "Cerrar sesión",
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await AuthService.logout();
                if (!context.mounted) return;
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()));
              }),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.landscape_outlined),
              selectedIcon: Icon(Icons.landscape),
              label: "Memoria"),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: "Adjudicatarios"),
          NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: "Mapa"),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: "Oráculo"),
        ],
      ),
    );
  }
}

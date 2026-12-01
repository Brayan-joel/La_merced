import "package:flutter/material.dart";
import "../models/adjudicatario.dart";
import "../services/adjudicatarios_service.dart";
import "../services/auth_service.dart";
import "../theme/app_theme.dart";

class HomeScreen extends StatelessWidget {
  final bool isAdmin;
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key, required this.isAdmin, required this.onNavigate});

  @override
  Widget build(BuildContext context) => CustomScrollView(slivers: [
    SliverPadding(padding: const EdgeInsets.fromLTRB(16, 20, 16, 8), sliver: SliverList.list(children: [
      Text("Tablero de la Memoria", style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 5),
      const Text("Voces, tierras y documentos que transformaron las faldas del Ilaló.", style: TextStyle(color: AppColors.secondary)),
      const SizedBox(height: 18),
      TextField(readOnly: true, onTap: () => onNavigate(1), decoration: const InputDecoration(hintText: "Buscar adjudicatario", prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 16),
      StreamBuilder<List<Adjudicatario>>(
        stream: AdjudicatariosService.watch(),
        builder: (context, snapshot) {
          final people = snapshot.data ?? const <Adjudicatario>[];
          final hectares = people.fold<double>(
            0,
            (total, person) => total + person.hectareas,
          );
          return Row(
            children: [
              Expanded(
                child: _Metric(
                  value: snapshot.hasError ? "—" : "${people.length}",
                  label: "familias",
                  icon: Icons.people_outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  value: snapshot.hasError
                      ? "—"
                      : hectares.toStringAsFixed(2).replaceAll(".", ","),
                  label: "hectáreas",
                  icon: Icons.grid_view_outlined,
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: StreamBuilder<List<RegisteredUser>>(
                    stream: AuthService.watchUsers(),
                    builder: (context, usersSnapshot) {
                      final pending = usersSnapshot.data
                              ?.where((user) =>
                                  user.status == AccountStatus.pending)
                              .length ??
                          0;
                      return _Metric(
                        value: usersSnapshot.hasError
                            ? "—"
                            : pending.toString(),
                        label: "pendientes",
                        icon: Icons.pending_actions_outlined,
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
      const SizedBox(height: 24),
      Text("Explora el archivo", style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
    ])),
    SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: SliverGrid.count(
      crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 3 : 1,
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 3.2,
      children: [
        _Access(title: "Adjudicatarios", subtitle: "Expedientes y familias", icon: Icons.people_outline, onTap: () => onNavigate(1)),
        _Access(title: "Mapa territorial", subtitle: "Lotes y linderos de 1988", icon: Icons.map_outlined, onTap: () => onNavigate(2)),
        _Access(title: "Oráculo del IERAC", subtitle: "Consulta la memoria documental", icon: Icons.auto_awesome_outlined, onTap: () => onNavigate(3)),
      ],
    )),
    SliverPadding(padding: const EdgeInsets.all(16), sliver: SliverList.list(children: [
      const SizedBox(height: 8),
      Text("Línea del tiempo", style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      const _Timeline(year: "1964", text: "Primera Ley de Reforma Agraria del Ecuador"),
      const _Timeline(year: "1988", text: "Adjudicación de lotes por el IERAC en La Merced"),
      const _Timeline(year: "Hoy", text: "Digitalización comunitaria de expedientes y testimonios"),
    ])),
  ]);
}

class _Metric extends StatelessWidget {
  final String value, label; final IconData icon;
  const _Metric({required this.value, required this.label, required this.icon});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)), child: Column(children: [Icon(icon, color: AppColors.olive, size: 20), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.primary)), Text(label, style: const TextStyle(fontSize: 11, color: AppColors.secondary))]));
}
class _Access extends StatelessWidget {
  final String title, subtitle; final IconData icon; final VoidCallback onTap;
  const _Access({required this.title, required this.subtitle, required this.icon, required this.onTap});
  @override Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(12), onTap: onTap, child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [CircleAvatar(backgroundColor: AppColors.muted, child: Icon(icon, color: AppColors.primary)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.secondary))])), const Icon(Icons.arrow_forward_ios, size: 14)]))));
}
class _Timeline extends StatelessWidget {
  final String year, text; const _Timeline({required this.year, required this.text});
  @override Widget build(BuildContext context) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(width: 48, child: Text(year, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary))), Column(children: [Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.olive, shape: BoxShape.circle)), Expanded(child: Container(width: 1, color: AppColors.border))]), Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(12, 0, 0, 22), child: Text(text))) ]));
}

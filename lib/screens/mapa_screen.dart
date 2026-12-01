import "package:flutter/material.dart";

import "../models/adjudicatario.dart";
import "../services/adjudicatarios_service.dart";
import "../theme/app_theme.dart";

class MapaScreen extends StatelessWidget {
  const MapaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Adjudicatario>>(
      stream: AdjudicatariosService.watch(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "No se pudo cargar el mapa (${snapshot.error}).",
              textAlign: TextAlign.center,
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final people = snapshot.data!;
        if (people.isEmpty) {
          return const Center(child: Text("No hay lotes registrados todavía."));
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final canvasWidth =
                constraints.maxWidth < 720 ? 720.0 : constraints.maxWidth;
            final canvasHeight =
                (people.length * 160 + 80).clamp(520, 20000).toDouble();

            return Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 0.7,
                    maxScale: 3,
                    boundaryMargin: const EdgeInsets.all(180),
                    child: Center(
                      child: SizedBox(
                        width: canvasWidth,
                        height: canvasHeight,
                        child: CustomPaint(
                          painter: _TerritoryPainter(),
                          child: Stack(
                            children: [
                              for (var index = 0;
                                  index < people.length;
                                  index++)
                                _Lot(
                                  left: canvasWidth / 2 - 125,
                                  top: 55 + index * 160,
                                  width: 250,
                                  height: 140,
                                  person: people[index],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Card(
                      color: AppColors.card.withValues(alpha: 0.96),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.map_outlined, color: AppColors.primary),
                            SizedBox(width: 9),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Mapa Territorial Interactivo",
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    "IERAC · Plano 1534 · Cerro Illaló, 1988",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Center(
                    child: Chip(
                      avatar: Icon(Icons.touch_app_outlined, size: 16),
                      label: Text("Toca un lote para ver sus datos"),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Lot extends StatelessWidget {
  final double left;
  final double top;
  final double width;
  final double height;
  final Adjudicatario person;

  const _Lot({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.person,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: AppColors.olive.withValues(alpha: 0.36),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.circular(5),
        ),
        child: InkWell(
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => _LandDialog(person: person),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "LOTE ${person.lote}",
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  Text("${person.hectareas} ha"),
                  Text(
                    person.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LandDialog extends StatefulWidget {
  final Adjudicatario person;

  const _LandDialog({required this.person});

  @override
  State<_LandDialog> createState() => _LandDialogState();
}

class _LandDialogState extends State<_LandDialog> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final person = widget.person;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              color: AppColors.primary,
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Lote No. ${person.lote}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          person.sector,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: "Cerrar",
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text("Terreno"),
                    icon: Icon(Icons.landscape_outlined),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text("Linderos"),
                    icon: Icon(Icons.explore_outlined),
                  ),
                ],
                selected: {tab},
                onSelectionChanged: (values) =>
                    setState(() => tab = values.first),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: tab == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final surface = _Info(
                                "Superficie",
                                "${person.hectareas} hectáreas",
                              );
                              final owner = _Info(
                                "Pertenece a",
                                person.nombreCompleto,
                              );

                              if (constraints.maxWidth < 420) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    owner,
                                    const SizedBox(height: 12),
                                    surface,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: owner),
                                  const SizedBox(width: 10),
                                  Expanded(child: surface),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          _Info(
                            "Aptitud del suelo",
                            person.aptitudSuelo,
                          ),
                          const SizedBox(height: 12),
                          _Info("Qué se cultivaba", person.cultivos),
                          const SizedBox(height: 12),
                          _Info(
                            "Características",
                            "${person.topografia}\n"
                                "${person.suelo}\n"
                                "${person.altitud}",
                          ),
                        ],
                      )
                    : Column(
                        children: person.linderos.entries
                            .map(
                              (entry) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.muted,
                                  child: Icon(
                                    Icons.explore,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                subtitle: Text(entry.value),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.olive,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TerritoryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final river = Paint()
      ..color = const Color(0xFF4A8FA8)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(20, 500)
      ..quadraticBezierTo(350, 450, 700, 510);
    canvas.drawPath(path, river);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

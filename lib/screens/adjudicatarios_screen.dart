import "package:flutter/material.dart";

import "../models/adjudicatario.dart";
import "../services/adjudicatarios_service.dart";
import "../theme/app_theme.dart";

class AdjudicatariosScreen extends StatefulWidget {
  const AdjudicatariosScreen({super.key});

  @override
  State<AdjudicatariosScreen> createState() => _AdjudicatariosScreenState();
}

class _AdjudicatariosScreenState extends State<AdjudicatariosScreen> {
  String query = "";

  void _openDetails(Adjudicatario person) {
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    if (isWide) {
      showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
            child: _Detail(person: person),
          ),
        ),
      );
    } else {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (_, controller) => _Detail(
            person: person,
            scrollController: controller,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Adjudicatario>>(
      stream: AdjudicatariosService.watch(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                "No se pudieron cargar los adjudicatarios. "
                "Verifica los permisos de Firestore. (${snapshot.error})",
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final normalizedQuery = query.trim().toLowerCase();
        final list = snapshot.data!.where((person) {
          final searchable =
              "${person.nombreCompleto} ${person.sector} ${person.lote}";
          return searchable.toLowerCase().contains(normalizedQuery);
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPadding = width >= 900 ? 32.0 : 16.0;
        final maxContentWidth = width >= 1200 ? 1100.0 : width;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    18,
                    horizontalPadding,
                    10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Registro de Adjudicatarios",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        onChanged: (value) => setState(() => query = value),
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: "Buscar por nombre, sector o lote",
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? _EmptySearch(query: query)
                  : Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentWidth),
                        child: width >= 700
                            ? GridView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  horizontalPadding,
                                  6,
                                  horizontalPadding,
                                  20,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: width >= 1100 ? 3 : 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: 116,
                                ),
                                itemCount: list.length,
                                itemBuilder: (_, index) => _PersonCard(
                                  person: list[index],
                                  onTap: () => _openDetails(list[index]),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  horizontalPadding,
                                  6,
                                  horizontalPadding,
                                  20,
                                ),
                                itemCount: list.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 9),
                                itemBuilder: (_, index) => _PersonCard(
                                  person: list[index],
                                  onTap: () => _openDetails(list[index]),
                                ),
                              ),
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

class _PersonCard extends StatelessWidget {
  final Adjudicatario person;
  final VoidCallback onTap;

  const _PersonCard({
    required this.person,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.muted,
                child: Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.nombreCompleto,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${person.sector}\nLote ${person.lote} · "
                      "${person.hectareas.toStringAsFixed(2)} ha",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final String query;

  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 48,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              "No se encontraron adjudicatarios",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (query.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Sin coincidencias para "$query"',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.secondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final Adjudicatario person;
  final ScrollController? scrollController;

  const _Detail({
    required this.person,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: AppColors.card,
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            if (scrollController != null)
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.nombreCompleto,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Adjudicatario IERAC · Lote ${person.lote}",
                        style: const TextStyle(color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
                if (scrollController == null)
                  IconButton(
                    tooltip: "Cerrar",
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip("${person.hectareas} ha"),
                _Chip(person.sector),
                _Chip(person.tiempoPosesion),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final sections = <Widget>[
                  _Section(
                    "Expediente",
                    "${person.expediente}\n"
                        "Providencia ${person.providencia}\n"
                        "${person.fechaProvidencia}",
                  ),
                  _Section("Aptitud del suelo", person.aptitudSuelo),
                  _Section("Cultivos", person.cultivos),
                  _Section(
                    "Suelo y topografía",
                    "${person.suelo}\n"
                        "${person.topografia}\n"
                        "${person.altitud}",
                  ),
                ];

                if (constraints.maxWidth < 600) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: sections,
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 150,
                  ),
                  itemCount: sections.length,
                  itemBuilder: (_, index) => sections[index],
                );
              },
            ),
            Text(
              "Linderos",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...person.linderos.entries.map(
              (entry) => ListTile(
                dense: true,
                leading: const Icon(
                  Icons.explore_outlined,
                  color: AppColors.olive,
                ),
                title: Text(
                  entry.key,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(entry.value),
              ),
            ),
            _Section("Valor cancelado", person.valorTotal),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;

  const _Chip(this.text);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(text),
      backgroundColor: AppColors.muted,
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.olive,
            ),
          ),
          const SizedBox(height: 6),
          Text(body),
        ],
      ),
    );
  }
}

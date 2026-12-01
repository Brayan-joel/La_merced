import "dart:io";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:file_picker/file_picker.dart";
import "package:flutter/material.dart";
import "package:tesseract_ocr/ocr_engine_config.dart";
import "package:tesseract_ocr/tesseract_ocr.dart";

import "../models/adjudicatario.dart";
import "../services/adjudicatarios_service.dart";
import "../services/auth_service.dart";
import "../theme/app_theme.dart";

class AdminScreen extends StatefulWidget {
  final SessionUser user;

  const AdminScreen({super.key, required this.user});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController tabs;
  late final List<Widget> tabViews;
  late final List<Tab> tabLabels;

  @override
  void initState() {
    super.initState();
    if (widget.user.isAdmin) {
      tabs = TabController(length: 3, vsync: this);
      tabLabels = const [
        Tab(icon: Icon(Icons.people_outline), text: "Usuarios"),
        Tab(icon: Icon(Icons.agriculture_outlined), text: "Adjudicatarios"),
        Tab(icon: Icon(Icons.document_scanner_outlined), text: "Digitalizar"),
      ];
      tabViews = [
        _UsersTab(currentUserUid: widget.user.uid),
        const _AdjudicatariosTab(),
        const _OcrTab(),
      ];
    } else {
      tabs = TabController(length: 1, vsync: this);
      tabLabels = const [
        Tab(icon: Icon(Icons.agriculture_outlined), text: "Adjudicatarios"),
      ];
      tabViews = const [_AdjudicatariosTab()];
    }
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de Administración"),
        bottom: TabBar(controller: tabs, tabs: tabLabels),
      ),
      body: TabBarView(controller: tabs, children: tabViews),
    );
  }
}

class _UsersTab extends StatelessWidget {
  final String currentUserUid;

  const _UsersTab({required this.currentUserUid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RegisteredUser>>(
      stream: AuthService.watchUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: "usuarios", error: snapshot.error);
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!;
        final pendingCount =
            users.where((user) => user.status == AccountStatus.pending).length;
        final activeCount =
            users.where((user) => user.status == AccountStatus.approved).length;
        final editorCount = users
            .where((user) =>
                user.status == AccountStatus.approved &&
                user.role == UserRole.editor)
            .length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              "Usuarios registrados",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              "Aprueba solicitudes y asigna los permisos de cada cuenta.",
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatCard(
                  label: "Registrados",
                  value: users.length.toString(),
                  icon: Icons.people_outline,
                ),
                _StatCard(
                  label: "Pendientes",
                  value: pendingCount.toString(),
                  icon: Icons.pending_actions_outlined,
                ),
                _StatCard(
                  label: "Activos",
                  value: activeCount.toString(),
                  icon: Icons.verified_user_outlined,
                ),
                _StatCard(
                  label: "Editores",
                  value: editorCount.toString(),
                  icon: Icons.edit_note_outlined,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text("Permisos", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const _RoleLegend(),
            const SizedBox(height: 14),
            if (users.isEmpty)
              const _EmptyPanel(
                icon: Icons.person_search_outlined,
                text: "Todavía no hay solicitudes de registro.",
              )
            else
              ...users.map(
                (user) => _UserCard(
                  user: user,
                  currentUserUid: currentUserUid,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RoleLegend extends StatelessWidget {
  const _RoleLegend();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoleDescription(
              role: "Usuario",
              description: "Consulta el archivo y sus adjudicatarios.",
            ),
            SizedBox(height: 8),
            _RoleDescription(
              role: "Editor",
              description: "Consulta y crea o modifica expedientes.",
            ),
            SizedBox(height: 8),
            _RoleDescription(
              role: "Administrador",
              description: "Gestiona usuarios, permisos y expedientes.",
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleDescription extends StatelessWidget {
  final String role;
  final String description;

  const _RoleDescription({required this.role, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$role: ", style: const TextStyle(fontWeight: FontWeight.w700)),
        Expanded(child: Text(description)),
      ],
    );
  }
}

class _UserCard extends StatelessWidget {
  final RegisteredUser user;
  final String currentUserUid;

  const _UserCard({
    required this.user,
    required this.currentUserUid,
  });

  Future<void> _update(
    BuildContext context, {
    required UserRole role,
    required AccountStatus status,
  }) async {
    try {
      await AuthService.updateUserAccess(
        user: user,
        role: role,
        status: status,
      );
    } on FirebaseException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No se pudo actualizar al usuario "
                "(${exception.code})."),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSelf = user.uid == currentUserUid;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.muted,
                  child: Icon(Icons.person_outline, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nombre,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        "@${user.username} · ${user.email}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: user.status),
              ],
            ),
            const SizedBox(height: 10),
            Text("Cédula: ${user.cedula}"),
            if (user.motivo.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text("Motivo: ${user.motivo}"),
            ],
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                DropdownButton<UserRole>(
                  value: user.role,
                  underline: const SizedBox.shrink(),
                  onChanged: isSelf
                      ? null
                      : (role) {
                          if (role != null) {
                            _update(
                              context,
                              role: role,
                              status: user.status,
                            );
                          }
                        },
                  items: UserRole.values
                      .map(
                        (role) => DropdownMenuItem(
                          value: role,
                          child: Text(role.label),
                        ),
                      )
                      .toList(),
                ),
                if (user.status == AccountStatus.pending) ...[
                  FilledButton.tonalIcon(
                    onPressed: () => _update(
                      context,
                      role: user.role,
                      status: AccountStatus.approved,
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text("Aprobar"),
                  ),
                  TextButton(
                    onPressed: () => _update(
                      context,
                      role: user.role,
                      status: AccountStatus.rejected,
                    ),
                    child: const Text("Rechazar"),
                  ),
                ] else
                  DropdownButton<AccountStatus>(
                    value: user.status,
                    underline: const SizedBox.shrink(),
                    onChanged: isSelf
                        ? null
                        : (status) {
                            if (status != null) {
                              _update(
                                context,
                                role: user.role,
                                status: status,
                              );
                            }
                          },
                    items: AccountStatus.values
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final AccountStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      AccountStatus.approved => AppColors.olive,
      AccountStatus.pending => Colors.orange.shade800,
      AccountStatus.rejected || AccountStatus.disabled => Colors.red.shade700,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AdjudicatariosTab extends StatelessWidget {
  const _AdjudicatariosTab();

  Future<void> _seed(BuildContext context) async {
    try {
      await AdjudicatariosService.seedInitialRecords();
    } on FirebaseException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No se pudieron cargar los datos base "
                "(${exception.code})."),
          ),
        );
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    Adjudicatario person,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar adjudicatario"),
        content:
            Text("¿Deseas eliminar el registro de ${person.nombreCompleto}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    try {
      await AdjudicatariosService.delete(person);
    } on FirebaseException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No se pudo eliminar el registro "
                "(${exception.code})."),
          ),
        );
      }
    }
  }

  Future<void> _edit(
    BuildContext context, {
    Adjudicatario? person,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _AdjudicatarioEditor(person: person),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Adjudicatario>>(
      stream: AdjudicatariosService.watch(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _LoadError(message: "adjudicatarios", error: snapshot.error);
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final people = snapshot.data!;
        final totalHectareas =
            people.fold<double>(0, (total, person) => total + person.hectareas);
        final wide = MediaQuery.sizeOf(context).width >= 760;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Dashboard de adjudicatarios",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.add),
                  label: const Text("Nuevo"),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatCard(
                  label: "Registros",
                  value: people.length.toString(),
                  icon: Icons.people_outline,
                ),
                _StatCard(
                  label: "Hectáreas",
                  value: totalHectareas.toStringAsFixed(2),
                  icon: Icons.landscape_outlined,
                ),
                _StatCard(
                  label: "Sectores",
                  value: people
                      .map((person) => person.sector)
                      .toSet()
                      .length
                      .toString(),
                  icon: Icons.place_outlined,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (people.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.folder_open_outlined,
                        size: 42,
                        color: AppColors.olive,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Aún no hay registros en Firestore.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _seed(context),
                        icon: const Icon(Icons.download_outlined),
                        label: const Text("Cargar los 3 registros de muestra"),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...people.map(
                (person) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      person.nombreCompleto,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      "Lote ${person.lote} · ${person.sector}\n"
                      "${person.hectareas.toStringAsFixed(2)} ha",
                    ),
                    isThreeLine: true,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.muted,
                      child: Icon(
                        Icons.agriculture_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    trailing: wide
                        ? Wrap(
                            children: [
                              IconButton(
                                tooltip: "Editar",
                                onPressed: () => _edit(context, person: person),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: "Eliminar",
                                onPressed: () => _delete(context, person),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          )
                        : PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == "edit") {
                                _edit(context, person: person);
                              } else {
                                _delete(context, person);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: "edit",
                                child: Text("Editar"),
                              ),
                              PopupMenuItem(
                                value: "delete",
                                child: Text("Eliminar"),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AdjudicatarioEditor extends StatefulWidget {
  final Adjudicatario? person;

  const _AdjudicatarioEditor({this.person});

  @override
  State<_AdjudicatarioEditor> createState() => _AdjudicatarioEditorState();
}

class _AdjudicatarioEditorState extends State<_AdjudicatarioEditor> {
  final formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> fields;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final person = widget.person;
    fields = {
      "nombre": TextEditingController(text: person?.nombre ?? ""),
      "apellido": TextEditingController(text: person?.apellido ?? ""),
      "cedula": TextEditingController(text: person?.cedula ?? ""),
      "edad": TextEditingController(text: person?.edad.toString() ?? ""),
      "estadoCivil": TextEditingController(text: person?.estadoCivil ?? ""),
      "expediente": TextEditingController(text: person?.expediente ?? ""),
      "providencia": TextEditingController(text: person?.providencia ?? ""),
      "fechaProvidencia":
          TextEditingController(text: person?.fechaProvidencia ?? ""),
      "hectareas": TextEditingController(
        text: person?.hectareas.toString() ?? "",
      ),
      "sector": TextEditingController(text: person?.sector ?? ""),
      "lote": TextEditingController(text: person?.lote ?? ""),
      "cultivos": TextEditingController(text: person?.cultivos ?? ""),
      "aptitudSuelo": TextEditingController(text: person?.aptitudSuelo ?? ""),
      "topografia": TextEditingController(text: person?.topografia ?? ""),
      "suelo": TextEditingController(text: person?.suelo ?? ""),
      "altitud": TextEditingController(text: person?.altitud ?? ""),
      "tiempoPosesion":
          TextEditingController(text: person?.tiempoPosesion ?? ""),
      "valorTotal": TextEditingController(text: person?.valorTotal ?? ""),
      for (final direction in const ["Norte", "Sur", "Este", "Oeste"])
        "lindero$direction": TextEditingController(
          text: person?.linderos[direction] ?? "",
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String value(String key) => fields[key]!.text.trim();

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final person = Adjudicatario(
      id: widget.person?.id ?? DateTime.now().microsecondsSinceEpoch,
      nombre: value("nombre"),
      apellido: value("apellido"),
      cedula: value("cedula"),
      edad: int.parse(value("edad")),
      estadoCivil: value("estadoCivil"),
      expediente: value("expediente"),
      providencia: value("providencia"),
      fechaProvidencia: value("fechaProvidencia"),
      hectareas: double.parse(value("hectareas").replaceAll(",", ".")),
      sector: value("sector"),
      lote: value("lote"),
      cultivos: value("cultivos"),
      aptitudSuelo: value("aptitudSuelo"),
      topografia: value("topografia"),
      suelo: value("suelo"),
      altitud: value("altitud"),
      tiempoPosesion: value("tiempoPosesion"),
      linderos: {
        for (final direction in const ["Norte", "Sur", "Este", "Oeste"])
          direction: value("lindero$direction"),
      },
      valorTotal: value("valorTotal"),
    );

    try {
      await AdjudicatariosService.save(person);
      if (mounted) Navigator.of(context).pop();
    } on FirebaseException catch (exception) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("No se pudo guardar el expediente "
                "(${exception.code})."),
          ),
        );
      }
    }
  }

  String? _required(String? text) =>
      text == null || text.trim().isEmpty ? "Campo requerido." : null;

  Widget _field(String key, String label, {int lines = 1, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: fields[key],
        minLines: lines,
        maxLines: lines > 1 ? lines : 1,
        validator: (text) {
          final requiredError = _required(text);
          if (requiredError != null) return requiredError;
          if (key == "edad" && int.tryParse(text!.trim()) == null) {
            return "Ingresa una edad válida.";
          }
          if (key == "hectareas") {
            final area = double.tryParse(text!.trim().replaceAll(",", "."));
            if (area == null || !area.isFinite || area <= 0) {
              return "Ingresa una superficie válida.";
            }
          }
          return null;
        },
        keyboardType: key == "edad" || key == "hectareas"
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: lines > 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.person == null ? "Nuevo adjudicatario" : "Editar expediente",
        ),
        actions: [
          TextButton.icon(
            onPressed: saving ? null : save,
            icon: const Icon(Icons.save_outlined),
            label: Text(saving ? "Guardando" : "Guardar"),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  "Datos personales",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _field("nombre", "Nombres *"),
                _field("apellido", "Apellidos *"),
                _field("cedula", "Cédula *"),
                _field("edad", "Edad *"),
                _field("estadoCivil", "Estado civil *"),
                const SizedBox(height: 8),
                Text(
                  "Datos del lote",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _field("lote", "Número de lote *"),
                _field("sector", "Sector *"),
                _field("hectareas", "Hectáreas *"),
                _field("expediente", "Expediente *"),
                _field("providencia", "Providencia *"),
                _field("fechaProvidencia", "Fecha de providencia *"),
                _field("tiempoPosesion", "Tiempo de posesión *"),
                _field("cultivos", "Cultivos *", lines: 3),
                _field("aptitudSuelo", "Aptitud del suelo *", lines: 2),
                _field("suelo", "Tipo de suelo *", lines: 2),
                _field("topografia", "Topografía *", lines: 2),
                _field("altitud", "Altitud *"),
                const SizedBox(height: 8),
                Text(
                  "Linderos",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final direction in const ["Norte", "Sur", "Este", "Oeste"])
                  _field(
                    "lindero$direction",
                    "$direction *",
                    lines: 2,
                  ),
                _field("valorTotal", "Valor cancelado *", lines: 2),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: saving ? null : save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(saving ? "Guardando..." : "Guardar expediente"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OcrTab extends StatefulWidget {
  const _OcrTab();

  @override
  State<_OcrTab> createState() => _OcrTabState();
}

class _OcrTabState extends State<_OcrTab> {
  final ocrController = TextEditingController();
  String? fileName;
  String ocrText = "";
  bool processing = false;

  @override
  void dispose() {
    ocrController.dispose();
    super.dispose();
  }

  Future<void> pickAndRead() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["png", "jpg", "jpeg"],
    );
    if (files.isEmpty || files.single.path == null) return;

    setState(() {
      fileName = files.single.name;
      processing = true;
      ocrText = "";
    });

    try {
      final text = await TesseractOcr.extractText(
        File(files.single.path!).path,
        config: const OCRConfig(language: "spa"),
      );
      if (mounted) {
        setState(() {
          ocrText = text;
          ocrController.text = text;
        });
      }
    } catch (exception) {
      if (mounted) {
        setState(
          () {
            ocrText =
                "No se pudo procesar la imagen. Verifica la configuración de "
                "Tesseract y el paquete de idioma español.\n$exception";
            ocrController.text = ocrText;
          },
        );
      }
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          "Centro OCR",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          "Digitaliza imágenes de expedientes IERAC y revisa el texto antes "
          "de incorporarlo al archivo.",
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: processing ? null : pickAndRead,
          icon: const Icon(Icons.upload_file),
          label: Text(fileName ?? "Seleccionar imagen del expediente"),
        ),
        if (processing) ...[
          const SizedBox(height: 18),
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          const Text("Reconociendo texto..."),
        ],
        if (ocrText.isNotEmpty) ...[
          const SizedBox(height: 18),
          TextField(
            controller: ocrController,
            maxLines: 16,
            decoration: const InputDecoration(
              labelText: "Texto reconocido",
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Revisa y copia el texto al expediente correspondiente. "
            "El OCR no guarda registros automáticamente.",
            style: TextStyle(color: AppColors.secondary),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: AppColors.olive),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyPanel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.secondary),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final Object? error;

  const _LoadError({required this.message, required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          "No se pudieron cargar $message. Revisa la conexión y las reglas "
          "de Firebase. ($error)",
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

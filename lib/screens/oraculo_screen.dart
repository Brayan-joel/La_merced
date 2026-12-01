import "package:flutter/material.dart";

import "../theme/app_theme.dart";

class _Message {
  final bool user;
  final String text;

  const _Message(this.user, this.text);
}

class OraculoScreen extends StatefulWidget {
  const OraculoScreen({super.key});

  @override
  State<OraculoScreen> createState() => _OraculoScreenState();
}

class _OraculoScreenState extends State<OraculoScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final messages = <_Message>[
    const _Message(
      false,
      "¡Bienvenido al Oráculo del IERAC! Puedo responder sobre las familias, "
      "tierras, linderos y cultivos documentados en La Merced. "
      "¿Qué deseas saber?",
    ),
  ];
  final suggestions = const [
    "¿Quién fue Margarita Catagña Malqui?",
    "¿Cómo era el Lote 10?",
    "¿Qué cultivos sembraban en 1988?",
    "¿Cuánto costaba la tierra en sucres?",
    "¿Qué es la Quebrada Guanguila?",
  ];

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  String answer(String question) {
    final value = question.toLowerCase();
    if (value.contains("margarita")) {
      return "Margarita Catagña Malqui recibió el Lote No. 10, de 3,96 "
          "hectáreas, mediante la Providencia 887630 del 26 de septiembre "
          "de 1988.";
    }
    if (value.contains("lote 10")) {
      return "El Lote 10 está en San José de Guantugloma. Tiene 3,96 ha, "
          "aptitud 50,5% agrícola, 49% forestal y 0,5% para construcciones.";
    }
    if (value.contains("cultiv")) {
      return "Se registraron maíz, arveja, trigo, cebada, papa y habas. "
          "También había bosque natural y áreas previstas para eucalipto.";
    }
    if (value.contains("sucres") || value.contains("cost")) {
      return "El Lote 10 costó S/. 44.100; el Lote 2, S/. 48.900; y el "
          "Lote 11, S/. 26.000, incluyendo linderación.";
    }
    if (value.contains("guanguila")) {
      return "La Quebrada Guanguila limita al sur con el Lote 10 a lo largo "
          "de 234 metros y drena las laderas del Illaló.";
    }
    return "Puedo ayudarte con los lotes 2, 10 y 11, las familias Catagña "
        "y Vilatuña, los cultivos, valores y condiciones del IERAC.";
  }

  void send([String? value]) {
    final question = (value ?? input.text).trim();
    if (question.isEmpty) return;

    setState(() {
      messages.add(_Message(true, question));
      messages.add(_Message(false, answer(question)));
      input.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth =
            constraints.maxWidth >= 900 ? 760.0 : constraints.maxWidth;

        return Column(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "El Oráculo del IERAC",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const Text(
                        "Historiador virtual de La Merced · 1988",
                        style: TextStyle(color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      ...messages.map(
                        (message) => Align(
                          alignment: message.user
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 520),
                            margin: const EdgeInsets.only(bottom: 9),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: message.user
                                  ? AppColors.primary
                                  : AppColors.muted,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              message.text,
                              style: TextStyle(
                                color: message.user
                                    ? Colors.white
                                    : AppColors.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (messages.length == 1) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            "PREGUNTAS SUGERIDAS",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.olive,
                            ),
                          ),
                        ),
                        ...suggestions.map(
                          (question) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: OutlinedButton(
                              onPressed: () => send(question),
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.all(12),
                              ),
                              child: Text(
                                question,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: input,
                            onSubmitted: send,
                            decoration: const InputDecoration(
                              hintText: "Pregunta sobre las familias...",
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: send,
                          icon: const Icon(Icons.send_outlined),
                        ),
                      ],
                    ),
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

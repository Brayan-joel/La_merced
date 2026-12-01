class Adjudicatario {
  final int id;
  final String nombre;
  final String apellido;
  final String cedula;
  final int edad;
  final String estadoCivil;
  final String expediente;
  final String providencia;
  final String fechaProvidencia;
  final double hectareas;
  final String sector;
  final String lote;
  final String cultivos;
  final String aptitudSuelo;
  final String topografia;
  final String suelo;
  final String altitud;
  final String tiempoPosesion;
  final Map<String, String> linderos;
  final String valorTotal;

  const Adjudicatario({
    required this.id, required this.nombre, required this.apellido,
    required this.cedula, required this.edad, required this.estadoCivil,
    required this.expediente, required this.providencia,
    required this.fechaProvidencia, required this.hectareas,
    required this.sector, required this.lote, required this.cultivos,
    required this.aptitudSuelo, required this.topografia,
    required this.suelo, required this.altitud, required this.tiempoPosesion,
    required this.linderos, required this.valorTotal,
  });

  String get nombreCompleto => "$nombre $apellido";

  Map<String, dynamic> toMap() => {
        "id": id,
        "nombre": nombre,
        "apellido": apellido,
        "cedula": cedula,
        "edad": edad,
        "estadoCivil": estadoCivil,
        "expediente": expediente,
        "providencia": providencia,
        "fechaProvidencia": fechaProvidencia,
        "hectareas": hectareas,
        "sector": sector,
        "lote": lote,
        "cultivos": cultivos,
        "aptitudSuelo": aptitudSuelo,
        "topografia": topografia,
        "suelo": suelo,
        "altitud": altitud,
        "tiempoPosesion": tiempoPosesion,
        "linderos": linderos,
        "valorTotal": valorTotal,
      };

  factory Adjudicatario.fromMap(Map<String, dynamic> data) {
    final rawLinderos = data["linderos"];
    final linderos = rawLinderos is Map
        ? rawLinderos.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : <String, String>{};

    return Adjudicatario(
      id: _asInt(data["id"]),
      nombre: data["nombre"] as String? ?? "",
      apellido: data["apellido"] as String? ?? "",
      cedula: data["cedula"] as String? ?? "",
      edad: _asInt(data["edad"]),
      estadoCivil: data["estadoCivil"] as String? ?? "",
      expediente: data["expediente"] as String? ?? "",
      providencia: data["providencia"] as String? ?? "",
      fechaProvidencia: data["fechaProvidencia"] as String? ?? "",
      hectareas: _asDouble(data["hectareas"]),
      sector: data["sector"] as String? ?? "",
      lote: data["lote"] as String? ?? "",
      cultivos: data["cultivos"] as String? ?? "",
      aptitudSuelo: data["aptitudSuelo"] as String? ?? "",
      topografia: data["topografia"] as String? ?? "",
      suelo: data["suelo"] as String? ?? "",
      altitud: data["altitud"] as String? ?? "",
      tiempoPosesion: data["tiempoPosesion"] as String? ?? "",
      linderos: linderos,
      valorTotal: data["valorTotal"] as String? ?? "",
    );
  }
}

int _asInt(Object? value) => value is num ? value.toInt() : 0;

double _asDouble(Object? value) => value is num ? value.toDouble() : 0;

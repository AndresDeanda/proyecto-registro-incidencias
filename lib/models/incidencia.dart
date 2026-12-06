class Incidencia {
  final int id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final DateTime fecha;
  bool resuelta;

  Incidencia({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.fecha,
    this.resuelta = false,
  });

  factory Incidencia.fromJson(Map<String, dynamic> json) {
    return Incidencia(
      id: json['id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      categoria: json['categoria'],
      fecha: DateTime.parse(json['fecha']),
      resuelta: json['resuelta'] == 1 || json['resuelta'] == true,
    );
  }
}
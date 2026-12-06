import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/incidencia.dart';

// Dirección del servidor. Se puede cambiar desde la app (botón de ajustes).
String baseUrl = 'http://192.168.1.68:3000';

// Comunicación con el servidor
class ApiService {
  static Future<List<Incidencia>> obtenerIncidencias() async {
    final respuesta = await http.get(Uri.parse('$baseUrl/incidencias'));

    if (respuesta.statusCode == 200) {
      final List datos = jsonDecode(respuesta.body);

      return datos.map((item) {
        return Incidencia.fromJson(item);
      }).toList();
    }

    throw Exception('No se pudieron consultar las incidencias');
  }

  static Future<Incidencia> registrarIncidencia({
    required String titulo,
    required String descripcion,
    required String categoria,
    required DateTime fecha,
  }) async {
    final respuesta = await http.post(
      Uri.parse('$baseUrl/incidencias'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'titulo': titulo,
        'descripcion': descripcion,
        'categoria': categoria,
        'fecha': fecha.toIso8601String(),
      }),
    );

    if (respuesta.statusCode == 201) {
      return Incidencia.fromJson(jsonDecode(respuesta.body));
    }

    throw Exception('No se pudo registrar la incidencia');
  }

  static Future<Incidencia> cambiarEstado(int id, bool resuelta) async {
    final respuesta = await http.patch(
      Uri.parse('$baseUrl/incidencias/$id/estado'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'resuelta': resuelta}),
    );

    if (respuesta.statusCode == 200) {
      return Incidencia.fromJson(jsonDecode(respuesta.body));
    }

    throw Exception('No se pudo actualizar el estado');
  }
}

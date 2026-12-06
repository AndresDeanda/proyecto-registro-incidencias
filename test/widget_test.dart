import 'package:flutter_test/flutter_test.dart';
import 'package:registro_incidencias/models/incidencia.dart';

void main() {
  test('Incidencia.fromJson convierte los datos del servidor', () {
    final incidencia = Incidencia.fromJson({
      'id': 1,
      'titulo': 'Computadora no enciende',
      'descripcion': 'No da video',
      'categoria': 'Computadoras',
      'fecha': '2026-12-05T10:00:00.000Z',
      'resuelta': 1,
    });

    expect(incidencia.id, 1);
    expect(incidencia.titulo, 'Computadora no enciende');
    expect(incidencia.resuelta, true);
  });
}

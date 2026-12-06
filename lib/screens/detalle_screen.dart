import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../widgets/etiqueta_estado.dart';

class DetalleScreen extends StatefulWidget {
  final Incidencia incidencia;
  final Future<void> Function(Incidencia, bool) onCambiarEstado;

  const DetalleScreen({
    super.key,
    required this.incidencia,
    required this.onCambiarEstado,
  });

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  bool actualizando = false;

  @override
  Widget build(BuildContext context) {
    final incidencia = widget.incidencia;

    final fecha =
        '${incidencia.fecha.day.toString().padLeft(2, '0')}/'
        '${incidencia.fecha.month.toString().padLeft(2, '0')}/'
        '${incidencia.fecha.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de incidencia'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              incidencia.titulo,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 22),
            Text(
              'Categoría: ${incidencia.categoria}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Fecha de registro: $fecha',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            const Text(
              'Descripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(incidencia.descripcion, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 25),
            const Text(
              'Estado de la incidencia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            EtiquetaEstado(resuelta: incidencia.resuelta),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(incidencia.resuelta ? 'Resuelta' : 'Pendiente'),
              value: incidencia.resuelta,
              onChanged: actualizando
                  ? null
                  : (value) async {
                      setState(() {
                        actualizando = true;
                      });

                      try {
                        await widget.onCambiarEstado(incidencia, value);

                        if (mounted) {
                          setState(() {});
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo actualizar el estado.'),
                            ),
                          );
                        }
                      }

                      if (mounted) {
                        setState(() {
                          actualizando = false;
                        });
                      }
                    },
            ),
            if (actualizando) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
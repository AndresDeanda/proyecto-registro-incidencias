import 'package:flutter/material.dart';

import '../models/incidencia.dart';

// Tarjeta que muestra una incidencia en el listado
class TarjetaIncidencia extends StatelessWidget {
  final Incidencia incidencia;
  final VoidCallback onTap;

  const TarjetaIncidencia({
    super.key,
    required this.incidencia,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: incidencia.resuelta
              ? Colors.green.shade100
              : Colors.orange.shade100,
          child: Icon(
            Icons.computer,
            color: incidencia.resuelta ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          incidencia.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(incidencia.categoria),
              const SizedBox(height: 5),
              Text(
                incidencia.resuelta ? 'Resuelta' : 'Pendiente',
                style: TextStyle(
                  color: incidencia.resuelta ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
import 'package:flutter/material.dart';

// Etiqueta animada que muestra el estado de una incidencia
class EtiquetaEstado extends StatelessWidget {
  final bool resuelta;

  const EtiquetaEstado({super.key, required this.resuelta});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: resuelta ? Colors.green.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        resuelta ? 'Resuelta' : 'Pendiente',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: resuelta ? Colors.green.shade800 : Colors.orange.shade800,
        ),
      ),
    );
  }
}

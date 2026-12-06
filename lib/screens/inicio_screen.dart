import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/incidencia.dart';
import '../services/api_service.dart';
import '../widgets/tarjeta_incidencia.dart';
import 'detalle_screen.dart';
import 'nueva_incidencia_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  List<Incidencia> incidencias = [];
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarIncidencias();
  }

  Future<void> cargarIncidencias() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final datos = await ApiService.obtenerIncidencias();

      if (!mounted) return;

      setState(() {
        incidencias = datos;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudo conectar con el servidor.';
      });
    }
  }

  Future<void> cambiarEstado(Incidencia incidencia, bool resuelta) async {
    final actualizada = await ApiService.cambiarEstado(incidencia.id, resuelta);

    setState(() {
      incidencia.resuelta = actualizada.resuelta;
    });
  }

  Future<void> configurarServidor() async {
    final controller = TextEditingController(text: baseUrl);

    final nueva = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dirección del servidor'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'http://192.168.1.68:3000',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (nueva == null || nueva.isEmpty) return;

    var url = nueva;
    if (!url.startsWith('http')) {
      url = 'http://$url';
    }
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }

    baseUrl = url;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('servidor_url', url);

    if (!mounted) return;

    cargarIncidencias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'InciTech',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: configurarServidor,
            icon: const Icon(Icons.settings),
            tooltip: 'Servidor',
          ),
          IconButton(
            onPressed: cargarIncidencias,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Incidencias tecnológicas',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Registra y consulta los problemas de tu universidad.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Incidencias registradas',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text('${incidencias.length} total'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: cargando
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 55,
                            color: Colors.blueGrey,
                          ),
                          const SizedBox(height: 12),
                          Text(error!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: cargarIncidencias,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    )
                  : incidencias.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 65,
                            color: Colors.blueGrey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No hay incidencias registradas',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                          Text('Presiona el botón para agregar una.'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: incidencias.length,
                      itemBuilder: (context, index) {
                        final incidencia = incidencias[index];

                        return TarjetaIncidencia(
                          incidencia: incidencia,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetalleScreen(
                                  incidencia: incidencia,
                                  onCambiarEstado: cambiarEstado,
                                ),
                              ),
                            );

                            if (mounted) setState(() {});
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
        onPressed: () async {
          final nuevaIncidencia = await Navigator.push<Incidencia>(
            context,
            MaterialPageRoute(
              builder: (context) => const NuevaIncidenciaScreen(),
            ),
          );

          if (nuevaIncidencia != null && mounted) {
            setState(() {
              incidencias.insert(0, nuevaIncidencia);
            });
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva incidencia'),
      ),
    );
  }
}

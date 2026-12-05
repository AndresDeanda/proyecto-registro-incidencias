import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io';

import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const InciTechApp());
}

// Cambiar esta dirección cuando probemos desde el celular físico.
const String baseUrl = 'http://192.168.1.68:3000';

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

class InciTechApp extends StatelessWidget {
  const InciTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InciTech',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      ),
      home: const InicioScreen(),
    );
  }
}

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
                                color: incidencia.resuelta
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                            title: Text(
                              incidencia.titulo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(incidencia.categoria),
                                  const SizedBox(height: 5),
                                  Text(
                                    incidencia.resuelta
                                        ? 'Resuelta'
                                        : 'Pendiente',
                                    style: TextStyle(
                                      color: incidencia.resuelta
                                          ? Colors.green
                                          : Colors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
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
                          ),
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

class NuevaIncidenciaScreen extends StatefulWidget {
  const NuevaIncidenciaScreen({super.key});

  @override
  State<NuevaIncidenciaScreen> createState() => _NuevaIncidenciaScreenState();
}

class _NuevaIncidenciaScreenState extends State<NuevaIncidenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();

  String categoria = 'Computadoras';
  bool guardando = false;
  XFile? imagen;

  @override
  void initState() {
    super.initState();
    cargarCategoriaGuardada();
  }

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final seleccionada = await picker.pickImage(source: ImageSource.gallery);

    if (seleccionada != null && mounted) {
      setState(() {
        imagen = seleccionada;
      });
    }
  }

  Future<void> cargarCategoriaGuardada() async {
    final prefs = await SharedPreferences.getInstance();
    final guardada = prefs.getString('ultima_categoria');

    if (guardada != null && mounted) {
      setState(() {
        categoria = guardada;
      });
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> guardarIncidencia() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      guardando = true;
    });

    try {
      final incidencia = await ApiService.registrarIncidencia(
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoria: categoria,
        fecha: DateTime.now(),
      );

      if (!mounted) return;

      Navigator.pop(context, incidencia);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar. Verifica el servidor.'),
        ),
      );

      setState(() {
        guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva incidencia'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Registrar un problema',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej. Computadora no enciende',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Describe el problema...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Computadoras',
                    child: Text('Computadoras'),
                  ),
                  DropdownMenuItem(
                    value: 'Red e internet',
                    child: Text('Red e internet'),
                  ),
                  DropdownMenuItem(
                    value: 'Impresoras',
                    child: Text('Impresoras'),
                  ),
                  DropdownMenuItem(
                    value: 'Proyectores',
                    child: Text('Proyectores'),
                  ),
                  DropdownMenuItem(value: 'Otros', child: Text('Otros')),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    setState(() {
                      categoria = value;
                    });

                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('ultima_categoria', value);
                  }
                },
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: seleccionarImagen,
                icon: const Icon(Icons.photo_library),
                label: const Text('Seleccionar imagen de galería'),
              ),
              if (imagen != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(imagen!.path),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: guardando ? null : guardarIncidencia,
                  icon: const Icon(Icons.save),
                  label: Text(
                    guardando ? 'Guardando...' : 'Guardar incidencia',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: incidencia.resuelta
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                incidencia.resuelta ? 'Resuelta' : 'Pendiente',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: incidencia.resuelta
                      ? Colors.green.shade800
                      : Colors.orange.shade800,
                ),
              ),
            ),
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

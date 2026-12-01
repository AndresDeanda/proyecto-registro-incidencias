
import 'package:flutter/material.dart';

void main() {
  runApp(const InciTechApp());
}

class Incidencia {
  final String titulo;
  final String descripcion;
  final String categoria;
  final DateTime fecha;
  bool resuelta;

  Incidencia({
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.fecha,
    this.resuelta = false,
  });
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769AA),
        ),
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
  final List<Incidencia> incidencias = [];

  void agregarIncidencia(Incidencia incidencia) {
    setState(() {
      incidencias.add(incidencia);
    });
  }

  void cambiarEstado(Incidencia incidencia, bool resuelta) {
    setState(() {
      incidencia.resuelta = resuelta;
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Incidencias tecnológicas',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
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
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('${incidencias.length} total'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: incidencias.isEmpty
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
                              setState(() {});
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

          if (nuevaIncidencia != null) {
            agregarIncidencia(nuevaIncidencia);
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
  State<NuevaIncidenciaScreen> createState() =>
      _NuevaIncidenciaScreenState();
}

class _NuevaIncidenciaScreenState extends State<NuevaIncidenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();

  String categoria = 'Computadoras';

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void guardarIncidencia() {
    if (_formKey.currentState!.validate()) {
      final incidencia = Incidencia(
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoria: categoria,
        fecha: DateTime.now(),
      );

      Navigator.pop(context, incidencia);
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
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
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
                  DropdownMenuItem(
                    value: 'Otros',
                    child: Text('Otros'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      categoria = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: guardarIncidencia,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar incidencia'),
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
  final Function(Incidencia, bool) onCambiarEstado;

  const DetalleScreen({
    super.key,
    required this.incidencia,
    required this.onCambiarEstado,
  });

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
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
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              incidencia.descripcion,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            const Text(
              'Estado de la incidencia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                incidencia.resuelta ? 'Resuelta' : 'Pendiente',
              ),
              value: incidencia.resuelta,
              onChanged: (value) {
                widget.onCambiarEstado(incidencia, value);
                setState(() {
                  incidencia.resuelta = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
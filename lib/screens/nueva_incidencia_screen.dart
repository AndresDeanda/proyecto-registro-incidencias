import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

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
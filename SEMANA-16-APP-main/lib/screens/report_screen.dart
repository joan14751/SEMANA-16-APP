import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // Controladores para los campos de texto
  final _title = TextEditingController();
  final _desc = TextEditingController();

  // Variables de estado
  String? selectedGarage;
  bool loading = false;
  List<Map<String, dynamic>>? garages;

  @override
  void initState() {
    super.initState();
    _loadGarages();
  }

  @override
  void dispose() {
    // Limpiamos los controladores al salir para liberar memoria
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _loadGarages() async {
    try {
      // 1. CORRECCIÓN IMPORTANTE: .select() sin tipos <...>
      final data = await Supabase.instance.client
          .from('garages')
          .select(); // Supabase v2 infiere el tipo automáticamente

      if (mounted) {
        setState(() {
          // Convertimos la data genérica a una lista de mapas tipada
          garages = List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar cocheras: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    // 2. Validaciones de formulario
    if (selectedGarage == null || _title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una cochera y pon un título')),
      );
      return;
    }

    // 3. Validación de seguridad: Usuario logueado
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No has iniciado sesión')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // 4. Insertar datos
      await Supabase.instance.client.from('reports').insert({
        'garage_id': selectedGarage,
        'profile_id': user.id,
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte enviado con éxito')),
      );
      Navigator.pop(context); // Volver atrás

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar incidencia')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dropdown de Cocheras
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Seleccionar Cochera',
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedGarage,
                items: (garages ?? []).map((g) {
                  return DropdownMenuItem(
                    // Convertimos ID a String para evitar errores si la DB usa int
                    value: g['id'].toString(), 
                    child: Text('Cochera ${g['number']}'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => selectedGarage = v),
              ),
              const SizedBox(height: 16),
              
              // Campo Título
              TextField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Título del problema',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Campo Descripción
              TextField(
                controller: _desc,
                decoration: const InputDecoration(
                  labelText: 'Descripción detallada',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              
              // Botón de Enviar
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          width: 24, 
                          height: 24, 
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text('ENVIAR REPORTE'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
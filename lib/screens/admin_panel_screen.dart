import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  // Tipado fuerte para la lista
  List<Map<String, dynamic>>? reports;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = Supabase.instance.client;
      
      // 1. CORRECCIÓN: Sintaxis v2.
      // Solicitamos reportes + nombre del perfil + numero de cochera
      final data = await client
          .from('reports')
          .select('*, profiles(display_name), garages(number)')
          .order('created_at', ascending: false); // 'descending' se llama 'ascending: false' en algunas versiones, o order directamente.

      if (mounted) {
        setState(() {
          reports = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar reportes: $e')),
        );
      }
    }
  }

  Future<void> _markResolved(String id) async {
    // Opcional: Mostrar carga pequeña o deshabilitar botón mientras procesa
    try {
      // 2. CORRECCIÓN: Update sin .execute()
      await Supabase.instance.client
          .from('reports')
          .update({'status': 'resolved'})
          .eq('id', id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incidencia resuelta')),
        );
      }
      
      // Recargar lista
      await _load();
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Admin - Incidencias')),
      body: reports == null || reports!.isEmpty
          ? const Center(child: Text('No hay incidencias reportadas.'))
          : ListView.separated(
              itemCount: reports!.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, i) {
                final r = reports![i];
                
                // 3. Extracción segura de datos anidados
                // Si la relación falla o es nula, mostramos un valor por defecto
                final garageNum = r['garages']?['number']?.toString() ?? 'Desc.';
                final userName = r['profiles']?['display_name'] ?? 'Desconocido';
                final isResolved = r['status'] == 'resolved';

                return ListTile(
                  leading: Icon(
                    isResolved ? Icons.check_circle : Icons.warning_amber,
                    color: isResolved ? Colors.green : Colors.orange,
                  ),
                  title: Text(
                    r['title'] ?? 'Sin título',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cochera #$garageNum'),
                      Text('Reportado por: $userName'),
                      if (r['description'] != null)
                        Text(
                          'Nota: ${r['description']}', 
                          maxLines: 2, 
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                    ],
                  ),
                  trailing: isResolved
                      ? const Text('Resuelto', style: TextStyle(color: Colors.green))
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _markResolved(r['id']),
                          child: const Text('Resolver'),
                        ),
                );
              },
            ),
    );
  }
}
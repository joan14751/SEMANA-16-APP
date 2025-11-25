import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OwnerAssignScreen extends StatefulWidget {
  const OwnerAssignScreen({super.key});

  @override
  State<OwnerAssignScreen> createState() => _OwnerAssignScreenState();
}

class _OwnerAssignScreenState extends State<OwnerAssignScreen> {
  // Tipado más fuerte para evitar errores
  List<Map<String, dynamic>>? garages;
  List<Map<String, dynamic>>? profiles;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = Supabase.instance.client;

      // 1. OPTIMIZACIÓN: Cargar ambos datos en paralelo
      final results = await Future.wait([
        client.from('garages').select().order('number', ascending: true),
        client.from('profiles').select(),
      ]);

      if (mounted) {
        setState(() {
          // Casteo seguro de la respuesta
          garages = List<Map<String, dynamic>>.from(results[0] as List);
          profiles = List<Map<String, dynamic>>.from(results[1] as List);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar: $e')),
        );
      }
    }
  }

  Future<void> _assign(String garageId, String profileId) async {
    setState(() => loading = true); // Mostrar carga mientras se guarda

    try {
      final client = Supabase.instance.client;

      // 2. CORRECCIÓN: Sintaxis v2 (sin .execute)
      
      // A. Crear registro en historial de asignaciones
      await client.from('assignments').insert({
        'garage_id': garageId, 
        'profile_id': profileId
      });

      // B. Actualizar el dueño actual en la tabla garages
      await client.from('garages').update({
        'owner_profile_id': profileId
      }).eq('id', garageId);

      // 3. UX: Recargar datos para ver el cambio en pantalla
      await _load();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Asignación guardada con éxito')),
        );
      }
    } catch (e) {
      if (mounted) {
        // Si falla, quitamos el loading para que el usuario pueda reintentar
        setState(() => loading = false); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al asignar: $e')),
        );
      }
    }
  }

  // Helper para buscar el nombre del dueño actual por su ID
  String _getOwnerName(String? ownerId) {
    if (ownerId == null) return 'Sin asignar';
    if (profiles == null) return ownerId;
    
    final owner = profiles!.firstWhere(
      (p) => p['id'] == ownerId,
      orElse: () => {'display_name': 'Desconocido'},
    );
    return owner['display_name'] ?? 'Sin nombre';
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Asignar propietario')),
      body: ListView.separated(
        itemCount: garages?.length ?? 0,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final g = garages![i];
          final currentOwnerId = g['owner_profile_id'];

          return ListTile(
            title: Text(
              'Cochera ${g['number']}', 
              style: const TextStyle(fontWeight: FontWeight.bold)
            ),
            subtitle: Text('Propietario actual: ${_getOwnerName(currentOwnerId)}'),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.edit),
              tooltip: 'Asignar nuevo dueño',
              onSelected: (profileId) => _assign(g['id'], profileId),
              itemBuilder: (context) {
                return (profiles ?? []).map<PopupMenuEntry<String>>((p) {
                  return PopupMenuItem(
                    value: p['id'].toString(),
                    child: Text(p['display_name'] ?? 'Usuario sin nombre'),
                  );
                }).toList();
              },
            ),
          );
        },
      ),
    );
  }
}
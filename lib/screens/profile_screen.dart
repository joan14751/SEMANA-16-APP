import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Asegúrate de que la ruta a tu widget sea correcta
import '../widgets/reservation_card.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  List<Map<String, dynamic>>? reservations;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) return; // Manejo de seguridad si no hay usuario

    try {
      // Optimizacion: Hacemos las dos peticiones al mismo tiempo
      final results = await Future.wait([
        // 1. Obtener perfil
        client.from('profiles').select().eq('id', user.id).single(),
        
        // 2. Obtener reservas con los datos de la cochera (garages)
        client
            .from('reservations')
            .select('*, garages(*)')
            .eq('profile_id', user.id)
            .order('start_at', ascending: false)
      ]);

      if (mounted) {
        setState(() {
          profile = results[0] as Map<String, dynamic>;
          // Convertimos la lista dinámica a una lista de mapas segura
          reservations = List<Map<String, dynamic>>.from(results[1] as List);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar perfil: $e')),
        );
      }
    }
  }

  Future<void> _cancelReservation(String reservationId) async {
    try {
      // Actualizamos el estado a 'cancelled'
      await Supabase.instance.client
          .from('reservations')
          .update({'status': 'cancelled'})
          .eq('id', reservationId); // .execute() eliminado

      // Recargamos la lista para ver los cambios
      // (Opcional: podrías actualizar la lista localmente para no recargar todo)
      _load(); 
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reserva cancelada')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cancelar: $e')),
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
      appBar: AppBar(title: const Text('Mi perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de datos del usuario
            Card(
              child: ListTile(
                leading: const Icon(Icons.person, size: 40),
                title: Text(
                  profile?['display_name'] ?? 'Usuario',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(profile?['phone'] ?? 'Sin teléfono'),
              ),
            ),
            const SizedBox(height: 20),
            
            const Text(
              'Historial de reservas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // Lista de reservas
            Expanded(
              child: reservations == null || reservations!.isEmpty
                  ? const Center(child: Text('No tienes reservas aún.'))
                  : ListView.builder(
                      itemCount: reservations!.length,
                      itemBuilder: (context, i) {
                        final r = reservations![i];
                        return ReservationCard(
                          reservation: r,
                          onCancel: () => _cancelReservation(r['id']),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
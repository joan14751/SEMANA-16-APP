import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/garage_card.dart';
import 'reservation_screen.dart';
// Asegúrate de que el archivo create_garage_screen.dart exista en la misma carpeta
import 'create_garage_screen.dart'; 

class GarageListScreen extends StatefulWidget {
  const GarageListScreen({super.key});

  @override
  State<GarageListScreen> createState() => _GarageListScreenState();
}

class _GarageListScreenState extends State<GarageListScreen> {
  List<Map<String, dynamic>>? garages;
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) {
        if (mounted) setState(() => loading = false);
        return;
      }

      // 1. Buscamos el perfil usando una LISTA para evitar errores si es nulo
      final List<dynamic> profileList = await client
          .from('profiles')
          .select()
          .eq('id', user.id);

      Map<String, dynamic>? profile;

      if (profileList.isNotEmpty) {
        profile = profileList.first as Map<String, dynamic>;
      }

      // === AUTO-REPARACIÓN ===
      // Si la lista estaba vacía (no hay perfil), lo creamos
      if (profile == null) {
        try {
          await client.from('profiles').insert({
            'id': user.id,
            'display_name': user.userMetadata?['display_name'] ?? 'Usuario',
          });
          
          // Volvemos a consultar inmediatamente
          final List<dynamic> newProfileList = await client
              .from('profiles')
              .select()
              .eq('id', user.id);
              
          if (newProfileList.isNotEmpty) {
            profile = newProfileList.first as Map<String, dynamic>;
          }
        } catch (e) {
          debugPrint('Error creando perfil: $e');
        }
      }

      if (profile == null) {
        if (mounted) {
          setState(() {
            errorMessage = 'Error crítico: No se pudo cargar tu perfil.';
            loading = false;
          });
        }
        return;
      }

      final buildingId = profile['building_id'];

      if (buildingId == null) {
        if (mounted) {
          setState(() {
            errorMessage = 'Aún no tienes un edificio asignado.\nContacta al administrador.';
            loading = false;
          });
        }
        return;
      }

      // 2. Obtener cocheras
      final List<dynamic> garagesData = await client
          .from('garages')
          .select()
          .eq('building_id', buildingId)
          .order('number', ascending: true);

      if (mounted) {
        setState(() {
          // Casteo seguro de Lista dinámica a Lista de Mapas
          garages = List<Map<String, dynamic>>.from(garagesData);
          loading = false;
          errorMessage = null; 
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error de conexión: $e';
          loading = false;
        });
      }
    }
  }

  Widget _buildMessage(String text, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.grey),
            const SizedBox(height: 20),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() => loading = true);
                _load();
              }, 
              child: const Text('Recargar')
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cocheras Disponibles')),
      
      // Botón Flotante (+): Corregido el parámetro builder
      floatingActionButton: FloatingActionButton(
        tooltip: 'Registrar nueva cochera',
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateGarageScreen(),
            ),
          );
          
          // Si regresamos con éxito (true), recargamos la lista
          if (result == true) {
            _load();
          }
        },
      ),

      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (errorMessage != null) {
      return ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: _buildMessage(errorMessage!, Icons.info_outline),
          )
        ],
      );
    }

    if (garages == null || garages!.isEmpty) {
      return ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: _buildMessage('No hay cocheras registradas.\nUsa el botón + para agregar.', Icons.garage),
          )
        ],
      );
    }

    return ListView.builder(
      itemCount: garages!.length,
      // Padding único y correcto para dejar espacio al botón flotante
      padding: const EdgeInsets.only(bottom: 80, left: 8, right: 8, top: 8),
      itemBuilder: (context, i) {
        final g = garages![i];
        return GarageCard(
          garage: g,
          onReserve: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReservationScreen(
                  garageId: g['id'].toString(),
                  garageNumber: g['number'].toString(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
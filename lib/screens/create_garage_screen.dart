import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateGarageScreen extends StatefulWidget {
  const CreateGarageScreen({super.key});

  @override
  State<CreateGarageScreen> createState() => _CreateGarageScreenState();
}

class _CreateGarageScreenState extends State<CreateGarageScreen> {
  final _numberController = TextEditingController();
  final _floorController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _numberController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  Future<void> _createGarage() async {
    // 1. Validar campos
    if (_numberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El número es obligatorio')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) throw 'No estás logueado';

      // 2. BUSQUEDA SEGURA DEL PERFIL
      // Usamos List<dynamic> para evitar el error de "Null subtype"
      final List<dynamic> profileList = await client
          .from('profiles')
          .select()
          .eq('id', user.id);

      Map<String, dynamic>? profile;

      if (profileList.isNotEmpty) {
        profile = profileList.first as Map<String, dynamic>;
      }

      // === AUTO-REPARACIÓN (Igual que en la otra pantalla) ===
      // Si el perfil no existe, lo creamos ahora mismo
      if (profile == null) {
        await client.from('profiles').insert({
          'id': user.id,
          'display_name': user.userMetadata?['display_name'] ?? 'Admin',
        });
        
        // Volvemos a buscarlo
        final newProfileList = await client
            .from('profiles')
            .select()
            .eq('id', user.id);
            
        if (newProfileList.isNotEmpty) {
          profile = newProfileList.first as Map<String, dynamic>;
        }
      }
      // ========================================================

      if (profile == null) {
        throw 'Error crítico: No se pudo cargar tu perfil de usuario.';
      }

      final buildingId = profile['building_id'];

      // 3. Validar Edificio
      if (buildingId == null) {
        throw 'Tu usuario no tiene un edificio asignado.\nVe a Supabase > Profiles y asigna el building_id.';
      }

      // 4. Crear la cochera
      await client.from('garages').insert({
        'building_id': buildingId,
        'number': _numberController.text.trim(),
        'floor': _floorController.text.trim(),
        'owner_profile_id': user.id,
        'allow_reservations': true,
      });

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Cochera creada con éxito!')),
      );
      Navigator.pop(context, true); 

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Nueva Cochera')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Icon(Icons.add_business, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 20),
              
              TextField(
                controller: _numberController,
                decoration: const InputDecoration(
                  labelText: 'Número de Cochera (Ej: 101)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 16),
              
              TextField(
                controller: _floorController,
                decoration: const InputDecoration(
                  labelText: 'Ubicación / Piso (Ej: Sótano 1)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.layers),
                ),
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _createGarage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('GUARDAR COCHERA'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}





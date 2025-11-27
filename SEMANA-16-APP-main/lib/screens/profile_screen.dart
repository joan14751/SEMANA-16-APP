import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  Map<String, dynamic>? _profile;
  String? _buildingName;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) return;

      // 1. Cargar Perfil de forma segura
      final List<dynamic> response = await client
          .from('profiles')
          .select()
          .eq('id', user.id);

      if (response.isEmpty) {
        setState(() => _loading = false);
        return;
      }

      final profileData = response.first as Map<String, dynamic>;
      String? bName = 'No asignado';

      // 2. Si tiene edificio, buscamos su nombre
      // AQUÍ ESTABA EL ERROR: Antes tu código fallaba si building_id era null.
      // Ahora verificamos con un "if" antes de buscar.
      if (profileData['building_id'] != null) {
        try {
          final buildingResponse = await client
              .from('buildings')
              .select('name')
              .eq('id', profileData['building_id'])
              .single();
          bName = buildingResponse['name'];
        } catch (e) {
          bName = 'Edificio no encontrado';
        }
      }

      if (mounted) {
        setState(() {
          _profile = profileData;
          _buildingName = bName;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      debugPrint('Error cargando perfil: $e');
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      // Regresa a la pantalla de login (asegúrate de tener la ruta configurada o usa pop)
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('No se encontró el perfil'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        child: Icon(Icons.person, size: 50),
                      ),
                      const SizedBox(height: 20),
                      
                      // Tarjeta de información
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              _buildRow(Icons.person, 'Nombre', _profile!['display_name'] ?? 'Sin nombre'),
                              const Divider(),
                              _buildRow(Icons.phone, 'Teléfono', _profile!['phone'] ?? 'Sin teléfono'),
                              const Divider(),
                              _buildRow(Icons.apartment, 'Edificio', _buildingName ?? 'Cargando...'),
                              const Divider(),
                              _buildRow(Icons.admin_panel_settings, 'Rol', _profile!['role'] ?? 'Residente'),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _signOut,
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text('CERRAR SESIÓN'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }
}
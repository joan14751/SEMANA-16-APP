import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'garage_list_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
import 'admin_panel_screen.dart';


class HomeScreen extends StatelessWidget {
const HomeScreen({super.key});


@override
Widget build(BuildContext context) {
final user = Supabase.instance.client.auth.currentUser;
return Scaffold(
appBar: AppBar(title: const Text('Cocheras - Inicio')),
body: Column(children: [
ListTile(title: const Text('Ver Cocheras'), leading: const Icon(Icons.local_parking), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GarageListScreen()))),
ListTile(title: const Text('Mi perfil'), leading: const Icon(Icons.person), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
ListTile(title: const Text('Reportar incidencia'), leading: const Icon(Icons.report), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen()))),
if (user != null) ListTile(title: const Text('Panel admin'), leading: const Icon(Icons.admin_panel_settings), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()))),
]),
);
}
}
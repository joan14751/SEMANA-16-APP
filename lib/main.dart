import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';


Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await dotenv.load();


await Supabase.initialize(
url: dotenv.env['SUPABASE_URL'] ?? 'https://qjhwjfbgdkhlrbrbtoux.supabase.co',
anonKey: dotenv.env['SUPABASE_ANNON_KEY'] ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFqaHdqZmJnZGtobHJicmJ0b3V4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwODg4NjksImV4cCI6MjA3OTY2NDg2OX0.tNDYsl92RspgYM7F3Zq8vqCHSIGlVTWdvkdn2G1D4Cw',
);


runApp(const GarageApp());
}


class GarageApp extends StatelessWidget {
const GarageApp({super.key});


@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Garage Manager',
debugShowCheckedModeBanner: false,
theme: ThemeData(primarySwatch: Colors.indigo),
home: const AuthGate(),
);
}
}


class AuthGate extends StatefulWidget {
const AuthGate({super.key});
@override
State<AuthGate> createState() => _AuthGateState();
}


class _AuthGateState extends State<AuthGate> {
final client = Supabase.instance.client;


@override
void initState() {
super.initState();
client.auth.onAuthStateChange.listen((e) {
setState(() {});
});
}


@override
Widget build(BuildContext context) {
final user = client.auth.currentUser;
if (user == null) return const LoginScreen();
return const HomeScreen();
}
}
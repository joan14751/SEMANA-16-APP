import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    // 1. Limpiar controladores para liberar memoria
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    // 2. Validaciones básicas antes de enviar a la red
    if (_name.text.trim().isEmpty || 
        _email.text.trim().isEmpty || 
        _password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    if (_password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La contraseña debe tener al menos 6 caracteres')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final client = Supabase.instance.client;

      // 3. Crear el usuario en Auth (Supabase v2)
      final authResponse = await client.auth.signUp(
        email: _email.text.trim(),
        password: _password.text,
        // Opcional: Guardar el nombre en la metadata del usuario también
        data: {'display_name': _name.text.trim()},
      );

      final user = authResponse.user;

      if (user == null) {
        throw 'No se pudo crear el usuario';
      }

      // 4. Crear el registro en la tabla pública 'profiles'
      // NOTA: .execute() ya no existe, se usa await directo sobre insert()
      await client.from('profiles').insert({
        'id': user.id, // Vinculamos con el ID de autenticación
        'display_name': _name.text.trim(),
        'email': _email.text.trim(), // Opcional, si tu tabla lo pide
      });

      if (!mounted) return;

      // Éxito: Navegar al Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );

    } on AuthException catch (e) {
      // Errores específicos de Supabase (ej. email ya registrado)
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message), 
          backgroundColor: Colors.red
        ),
      );
    } catch (e) {
      // Otros errores
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error inesperado: $e'), 
          backgroundColor: Colors.red
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _register,
                  child: _loading
                      ? const SizedBox(
                          height: 24, 
                          width: 24, 
                          child: CircularProgressIndicator(strokeWidth: 2.5)
                        )
                      : const Text('REGISTRARSE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
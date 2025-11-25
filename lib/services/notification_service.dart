import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  static Future<void> initialize() async {
    await Firebase.initializeApp();

    // 1. Solicitar permisos
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    // 2. Obtener token FCM
    final token = await messaging.getToken();

    if (token != null) {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      // 3. Guardar token en la tabla profiles
      if (user != null) {
        await client.from('profiles').upsert({
          'id': user.id,
          'fcm_token': token,
        });
      }
    }

    // 4. Manejar notificaciones en foreground
    FirebaseMessaging.onMessage.listen((msg) {
      print('📩 FCM Message: ${msg.notification?.title}');
    });
  }
}

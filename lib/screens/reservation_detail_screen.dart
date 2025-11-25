import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/date_utils.dart';

class ReservationDetailScreen extends StatelessWidget {
  final Map<String, dynamic> reservation;

  const ReservationDetailScreen({
    super.key,
    required this.reservation,
  });

  Future<void> _cancel(BuildContext context) async {
    final id = reservation['id'];
    try {
      await Supabase.instance.client
          .from('reservations')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva cancelada')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final garage = reservation['garages'] ?? reservation['garage'];
    final garageNumber = garage != null ? garage['number'] : reservation['garage_id'];

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de reserva')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cochera: $garageNumber'),
            Text('Inicio: ${fmt(DateTime.parse(reservation['start_at']))}'),
            Text('Fin: ${fmt(DateTime.parse(reservation['end_at']))}'),
            Text('Estado: ${reservation['status']}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _cancel(context),
              child: const Text('Cancelar Reserva'),
            ),
          ],
        ),
      ),
    );
  }
}

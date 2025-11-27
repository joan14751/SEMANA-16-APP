import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart'; // Asegúrate de tener intl en pubspec.yaml

class ReservationScreen extends StatefulWidget {
  final String garageId;
  final String garageNumber;

  const ReservationScreen({
    super.key,
    required this.garageId,
    required this.garageNumber,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _loading = false;

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _submitReservation() async {
    if (_selectedDate == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona fecha y horas')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw 'Usuario no identificado';

      // Construir las fechas completas (DateTime + TimeOfDay)
      final startDateTime = DateTime(
        _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
        _startTime!.hour, _startTime!.minute
      );

      final endDateTime = DateTime(
        _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
        _endTime!.hour, _endTime!.minute
      );

      if (endDateTime.isBefore(startDateTime)) {
        throw 'La hora de fin debe ser después de la hora de inicio';
      }

      // Insertar en Supabase
      await Supabase.instance.client.from('reservations').insert({
        'garage_id': widget.garageId,
        'profile_id': user.id,
        'start_at': startDateTime.toIso8601String(),
        'end_at': endDateTime.toIso8601String(),
        'status': 'pending' // o 'approved' según tu lógica
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva creada con éxito')),
      );
      Navigator.pop(context); // Volver a la lista

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reservar Cochera ${widget.garageNumber}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(_selectedDate == null 
                ? 'Seleccionar Fecha' 
                : 'Fecha: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDate,
              tileColor: Colors.grey[200],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: Text(_startTime == null 
                      ? 'Hora Inicio' 
                      : _startTime!.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _selectTime(true),
                    tileColor: Colors.grey[200],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ListTile(
                    title: Text(_endTime == null 
                      ? 'Hora Fin' 
                      : _endTime!.format(context)),
                    trailing: const Icon(Icons.access_time_filled),
                    onTap: () => _selectTime(false),
                    tileColor: Colors.grey[200],
                  ),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _loading ? null : _submitReservation,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: _loading 
                ? const CircularProgressIndicator() 
                : const Text('CONFIRMAR RESERVA'),
            )
          ],
        ),
      ),
    );
  }
}
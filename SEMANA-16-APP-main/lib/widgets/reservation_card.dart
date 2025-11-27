import 'package:flutter/material.dart';
import '../utils/date_utils.dart';


class ReservationCard extends StatelessWidget {
final Map<String, dynamic> reservation;
final VoidCallback? onCancel;


const ReservationCard({super.key, required this.reservation, this.onCancel});


@override
Widget build(BuildContext context) {
return Card(
child: ListTile(
title: Text('Cochera: ${reservation['garage']['number'] ?? reservation['garage_id']}'),
subtitle: Text('${fmt(DateTime.parse(reservation['start_at']))} → ${fmt(DateTime.parse(reservation['end_at']))}'),
trailing: onCancel != null ? IconButton(icon: const Icon(Icons.cancel), onPressed: onCancel) : null,
),
);
}
}
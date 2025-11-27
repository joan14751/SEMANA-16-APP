import 'package:flutter/material.dart';


class GarageCard extends StatelessWidget {
final Map<String, dynamic> garage;
final VoidCallback onReserve;


const GarageCard({super.key, required this.garage, required this.onReserve});


@override
Widget build(BuildContext context) {
return Card(
child: ListTile(
leading: const Icon(Icons.local_parking),
title: Text('Cochera ${garage['number']}'),
subtitle: Text('Piso: ${garage['floor'] ?? '-'}'),
trailing: ElevatedButton(onPressed: onReserve, child: const Text('Reservar')),
),
);
}
}
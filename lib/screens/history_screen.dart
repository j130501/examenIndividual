import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/firestore_service.dart';

class HistoryScreen extends StatefulWidget {
  final String userId;

  const HistoryScreen({super.key, required this.userId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreService _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Préstamos')),
      body: StreamBuilder<List<Reservation>>(
        stream: _service.getUserReservations(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return const Center(child: Text('No hay préstamos registrados'));
          }

          return ListView.builder(
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(reservation.equipmentName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estado: ${reservation.status}'),
                      if (reservation.fineAmount != null)
                        Text('Multa: S/ ${reservation.fineAmount}'),
                    ],
                  ),
                  trailing: reservation.fineAmount != null
                      ? const Icon(Icons.warning, color: Colors.orange)
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
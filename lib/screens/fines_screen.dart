import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/firestore_service.dart';

class FinesScreen extends StatefulWidget {
  const FinesScreen({super.key});

  @override
  State<FinesScreen> createState() => _FinesScreenState();
}

class _FinesScreenState extends State<FinesScreen> {
  final FirestoreService _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Multas por Retraso')),
      body: StreamBuilder<List<Reservation>>(
        stream: _service.getOverdueReservations(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return const Center(child: Text('No hay multas pendientes'));
          }

          return ListView.builder(
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              final daysLate = DateTime.now()
                  .difference(reservation.endDate.toDate())
                  .inDays;
              final fineAmount = daysLate * 10.0;

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(reservation.equipmentName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Usuario: ${reservation.userId}'),
                      Text('Días de retraso: $daysLate'),
                      Text('Multa: S/ $fineAmount'),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.attach_money),
                    onPressed: () async {
                      await _service.applyLateFine(
                        reservationId: reservation.id,
                        daysLate: daysLate,
                        amount: fineAmount,
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
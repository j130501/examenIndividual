import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment.dart';
import '../utils/image_utils.dart';
import 'reservation_screen.dart';
import 'history_screen.dart'; // IMPORTAR HistoryScreen

class EquipmentListScreen extends StatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _userId = 'test_user'; // Cambia por el ID real del usuario

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Equipos'),
        actions: [
          // BOTÓN DE HISTORIAL - OPCIÓN A
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryScreen(
                    userId: _userId, // Pasa el userId
                  ),
                ),
              );
            },
            tooltip: 'Ver mi historial',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('equipment').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final equipmentList = snapshot.data!.docs
              .map((doc) => Equipment.fromFirestore(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();

          return ListView.builder(
            itemCount: equipmentList.length,
            itemBuilder: (context, index) {
              final equipment = equipmentList[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: equipment.imageUrls.isNotEmpty
                      ? DriveImage(
                          url: equipment.imageUrls.first,
                          width: 50,
                          height: 50,
                        )
                      : const Icon(Icons.camera_alt),
                  title: Text(equipment.name),
                  subtitle: Text('${equipment.type} - ${equipment.status}'),
                  trailing: equipment.isBlocked
                      ? const Icon(Icons.block, color: Colors.red)
                      : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ReservationScreen(equipment: equipment),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
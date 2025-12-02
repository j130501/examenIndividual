import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class BlockEquipmentScreen extends StatefulWidget {
  final String equipmentId;

  const BlockEquipmentScreen({super.key, required this.equipmentId});

  @override
  State<BlockEquipmentScreen> createState() => _BlockEquipmentScreenState();
}

class _BlockEquipmentScreenState extends State<BlockEquipmentScreen> {
  bool _isBlocked = false;
  final FirestoreService _service = FirestoreService();

  Future<void> _toggleBlock() async {
    try {
      await _service.blockEquipment(widget.equipmentId, !_isBlocked);
      setState(() {
        _isBlocked = !_isBlocked;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isBlocked ? 'Equipo bloqueado' : 'Equipo desbloqueado'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bloquear Equipo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isBlocked ? Icons.block : Icons.check_circle,
              size: 100,
              color: _isBlocked ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              _isBlocked ? 'EQUIPO BLOQUEADO' : 'EQUIPO DISPONIBLE',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _isBlocked ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _toggleBlock,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isBlocked ? Colors.green : Colors.red,
                minimumSize: const Size(200, 50),
              ),
              child: Text(
                _isBlocked ? 'DESBLOQUEAR' : 'BLOQUEAR',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
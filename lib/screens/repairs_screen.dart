import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class RepairsScreen extends StatefulWidget {
  final String equipmentId;

  const RepairsScreen({super.key, required this.equipmentId});

  @override
  State<RepairsScreen> createState() => _RepairsScreenState();
}

class _RepairsScreenState extends State<RepairsScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final FirestoreService _service = FirestoreService();

  Future<void> _registerRepair() async {
    if (_descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese una descripción')),
      );
      return;
    }

    try {
      await _service.registerRepair(
        equipmentId: widget.equipmentId,
        description: _descriptionController.text,
      );

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reparación registrada')),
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
      appBar: AppBar(title: const Text('Registrar Reparación')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción de la reparación',
                        border: OutlineInputBorder(),
                        hintText: 'Describa el problema y la solución aplicada',
                      ),
                      maxLines: 10,
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _registerRepair,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Registrar Reparación'),
            ),
          ],
        ),
      ),
    );
  }
}
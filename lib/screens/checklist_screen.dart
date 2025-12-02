import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class ChecklistScreen extends StatefulWidget {
  final String reservationId;

  const ChecklistScreen({super.key, required this.reservationId});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final Map<String, bool> _checklist = {
    'Limpio': false,
    'Funciona correctamente': false,
    'Sin daños visibles': false,
    'Accesorios completos': false,
  };
  final List<String> _images = [];
  final FirestoreService _service = FirestoreService();

  void _toggleItem(String key) {
    setState(() {
      _checklist[key] = !(_checklist[key] ?? false);
    });
  }

  void _addImage() {
    // Simulación de tomar foto
    setState(() {
      _images.add('https://via.placeholder.com/150');
    });
  }

  Future<void> _submitChecklist() async {
    try {
      await _service.updateChecklist(
        reservationId: widget.reservationId,
        checklist: _checklist,
        images: _images,
      );

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Checklist guardado')),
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
      appBar: AppBar(title: const Text('Checklist de Entrega')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Verificar estado del equipo:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ..._checklist.keys.map((key) {
                      return CheckboxListTile(
                        title: Text(key),
                        value: _checklist[key] ?? false,
                        onChanged: (_) => _toggleItem(key),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _addImage,
                      child: const Text('Tomar Foto del Estado'),
                    ),
                    const SizedBox(height: 20),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: _images.length,
                      itemBuilder: (context, index) {
                        return Image.network(_images[index]);
                      },
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _submitChecklist,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Completar Checklist'),
            ),
          ],
        ),
      ),
    );
  }
}
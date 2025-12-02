import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AgreementScreen extends StatefulWidget {
  final String reservationId;

  const AgreementScreen({super.key, required this.reservationId});

  @override
  State<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends State<AgreementScreen> {
  bool _accepted = false;
  final FirestoreService _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acuerdo de Responsabilidad')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Términos y Condiciones',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    Text('1. El equipo debe ser usado únicamente para fines académicos.'),
                    SizedBox(height: 8),
                    Text('2. El usuario es responsable del equipo durante el período de préstamo.'),
                    SizedBox(height: 8),
                    Text('3. Se deben reportar inmediatamente cualquier daño o problema.'),
                    SizedBox(height: 8),
                    Text('4. El retraso en la devolución generará multas automáticas.'),
                    SizedBox(height: 8),
                    Text('5. Los daños no reportados serán responsabilidad del usuario.'),
                  ],
                ),
              ),
            ),
            CheckboxListTile(
              title: const Text('Acepto los términos y condiciones'),
              value: _accepted,
              onChanged: (value) {
                setState(() {
                  _accepted = value ?? false;
                });
              },
            ),
            ElevatedButton(
              onPressed: _accepted
                  ? () async {
                      try {
                        await _service.signAgreement(widget.reservationId);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Acuerdo firmado')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Firmar Acuerdo'),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment.dart';
import '../services/firestore_service.dart';

class ReservationScreen extends StatefulWidget {
  final Equipment equipment;

  const ReservationScreen({super.key, required this.equipment});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime? _startDate;
  TimeOfDay? _startTime;
  DateTime? _endDate;
  TimeOfDay? _endTime;
  final FirestoreService _service = FirestoreService();

  Future<void> _selectDateTime(
      BuildContext context, bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          if (isStart) {
            _startDate = date;
            _startTime = time;
          } else {
            _endDate = date;
            _endTime = time;
          }
        });
      }
    }
  }

  Future<void> _confirmReservation() async {
    if (_startDate == null ||
        _startTime == null ||
        _endDate == null ||
        _endTime == null) return;

    final startDateTime = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    final endDateTime = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    if (endDateTime.isBefore(startDateTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fecha final debe ser después de la inicial')),
      );
      return;
    }

    try {
      await _service.createReservation(
        userId: 'test_user', // Cambiar por usuario real
        equipmentId: widget.equipment.id,
        equipmentName: widget.equipment.name,
        startDate: Timestamp.fromDate(startDateTime),
        endDate: Timestamp.fromDate(endDateTime),
      );

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva confirmada')),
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
      appBar: AppBar(title: Text('Reservar ${widget.equipment.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Fecha y Hora de Inicio'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => _selectDateTime(context, true),
                      child: Text(_startDate == null
                          ? 'Seleccionar'
                          : '${_startDate!.day}/${_startDate!.month}/${_startDate!.year} ${_startTime!.hour}:${_startTime!.minute}'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Fecha y Hora de Fin'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => _selectDateTime(context, false),
                      child: Text(_endDate == null
                          ? 'Seleccionar'
                          : '${_endDate!.day}/${_endDate!.month}/${_endDate!.year} ${_endTime!.hour}:${_endTime!.minute}'),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _confirmReservation,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Confirmar Reserva'),
            ),
          ],
        ),
      ),
    );
  }
}
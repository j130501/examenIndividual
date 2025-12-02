import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/equipment.dart';
import '../models/reservation.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // RF1: Inventario
  Stream<List<Equipment>> getEquipment() {
    return _firestore
        .collection('equipment')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Equipment.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // HU-C1: Reservar equipo
  Future<void> createReservation({
    required String userId,
    required String equipmentId,
    required String equipmentName,
    required Timestamp startDate,
    required Timestamp endDate,
  }) async {
    await _firestore.collection('reservations').add({
      'userId': userId,
      'equipmentId': equipmentId,
      'equipmentName': equipmentName,
      'startDate': startDate,
      'endDate': endDate,
      'status': 'pending',
      'agreementSigned': false,
      'checkoutImages': [],
      'returnImages': [],
      'createdAt': Timestamp.now(),
    });
  }

  // HU-C2: Firmar acuerdo
  Future<void> signAgreement(String reservationId) async {
    await _firestore.collection('reservations').doc(reservationId).update({
      'agreementSigned': true,
      'signedAt': Timestamp.now(),
    });
  }

  // HU-C3: Reportar daño con fotos
  Future<void> reportDamage({
    required String reservationId,
    required List<String> images,
    required String description,
  }) async {
    await _firestore.collection('reservations').doc(reservationId).update({
      'returnImages': images,
      'damageDescription': description,
      'status': 'damaged',
      'returnedAt': Timestamp.now(),
    });
  }

  // HU-C4: Ver historial
  Stream<List<Reservation>> getUserReservations(String userId) {
    return _firestore
        .collection('reservations')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reservation.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // HU-E1: Checklist con fotos
  Future<void> updateChecklist({
    required String reservationId,
    required Map<String, dynamic> checklist,
    required List<String> images,
  }) async {
    await _firestore.collection('reservations').doc(reservationId).update({
      'checkoutChecklist': checklist,
      'checkoutImages': images,
      'status': 'checked_out',
      'checkedOutAt': Timestamp.now(),
    });
  }

  // HU-E2: Bloquear equipos
  Future<void> blockEquipment(String equipmentId, bool block) async {
    await _firestore.collection('equipment').doc(equipmentId).update({
      'isBlocked': block,
      'status': block ? 'maintenance' : 'available',
    });
  }

  // HU-E3: Aplicar multas automáticas
  Future<void> applyLateFine({
    required String reservationId,
    required int daysLate,
    required double amount,
  }) async {
    await _firestore.collection('reservations').doc(reservationId).update({
      'fineAmount': amount,
      'fineReason': 'Retraso: $daysLate días',
      'fineAppliedAt': Timestamp.now(),
    });
  }

  // HU-E4: Registro de reparaciones
  Future<void> registerRepair({
    required String equipmentId,
    required String description,
  }) async {
    await _firestore.collection('repairs').add({
      'equipmentId': equipmentId,
      'description': description,
      'date': Timestamp.now(),
      'status': 'pending',
    });
  }

  // RF3: Buscar reservas atrasadas
  Stream<List<Reservation>> getOverdueReservations() {
    final now = Timestamp.now();
    return _firestore
        .collection('reservations')
        .where('status', isEqualTo: 'checked_out')
        .where('endDate', isLessThan: now)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Reservation.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // RF4: Reportes de uso - CORREGIDO
  Future<int> getEquipmentUsage(String equipmentId) async {
    try {
      final querySnapshot = await _firestore
          .collection('reservations')
          .where('equipmentId', isEqualTo: equipmentId)
          .get();
      
      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting equipment usage: $e');
      return 0;
    }
  }

  // RF5: Verificar rol
  Future<String> getUserRole(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      final data = doc.data();
      return data?['role'] as String? ?? 'student';
    } catch (e) {
      print('Error getting user role: $e');
      return 'student';
    }
  }

  // RF6: Crear notificación
  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    await _firestore.collection('notifications').add({
      'userId': userId,
      'title': title,
      'message': message,
      'read': false,
      'createdAt': Timestamp.now(),
    });
  }
}
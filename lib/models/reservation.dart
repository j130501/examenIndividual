import 'package:cloud_firestore/cloud_firestore.dart';

class Reservation {
  final String id;
  final String userId;
  final String equipmentId;
  final String equipmentName;
  final Timestamp startDate;
  final Timestamp endDate;
  final String status;
  final bool agreementSigned;
  final List<String> checkoutImages;
  final List<String> returnImages;
  final double? fineAmount;
  final String? fineReason;
  final String? damageDescription;

  Reservation({
    required this.id,
    required this.userId,
    required this.equipmentId,
    required this.equipmentName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.agreementSigned,
    required this.checkoutImages,
    required this.returnImages,
    this.fineAmount,
    this.fineReason,
    this.damageDescription,
  });

  factory Reservation.fromFirestore(Map<String, dynamic> data, String id) {
    return Reservation(
      id: id,
      userId: data['userId'] ?? '',
      equipmentId: data['equipmentId'] ?? '',
      equipmentName: data['equipmentName'] ?? '',
      startDate: data['startDate'] ?? Timestamp.now(),
      endDate: data['endDate'] ?? Timestamp.now(),
      status: data['status'] ?? '',
      agreementSigned: data['agreementSigned'] ?? false,
      checkoutImages: List<String>.from(data['checkoutImages'] ?? []),
      returnImages: List<String>.from(data['returnImages'] ?? []),
      fineAmount: data['fineAmount']?.toDouble(),
      fineReason: data['fineReason'],
      damageDescription: data['damageDescription'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'equipmentId': equipmentId,
      'equipmentName': equipmentName,
      'startDate': startDate,
      'endDate': endDate,
      'status': status,
      'agreementSigned': agreementSigned,
      'checkoutImages': checkoutImages,
      'returnImages': returnImages,
      if (fineAmount != null) 'fineAmount': fineAmount,
      if (fineReason != null) 'fineReason': fineReason,
      if (damageDescription != null) 'damageDescription': damageDescription,
    };
  }
}
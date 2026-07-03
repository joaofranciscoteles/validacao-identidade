import 'package:cloud_firestore/cloud_firestore.dart';

class ValidationRequest {
  const ValidationRequest({
    required this.id,
    required this.ownerId,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.completedAt,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  final String id;
  final String ownerId;
  final String status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? completedAt;
  final double? latitude;
  final double? longitude;
  final double? accuracy;

  String get link => 'https://validacao-identidade.web.app/validar?token=$id';

  bool get isExpired =>
      status == 'pending' && DateTime.now().isAfter(expiresAt);

  factory ValidationRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    final location = data['location'] as Map<String, dynamic>?;

    return ValidationRequest(
      id: document.id,
      ownerId: data['ownerId'] as String,
      status: data['status'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      latitude: (location?['latitude'] as num?)?.toDouble(),
      longitude: (location?['longitude'] as num?)?.toDouble(),
      accuracy: (location?['accuracy'] as num?)?.toDouble(),
    );
  }
}

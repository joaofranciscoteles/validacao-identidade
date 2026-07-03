import 'package:cloud_firestore/cloud_firestore.dart';

class PublicValidationRequest {
  const PublicValidationRequest({
    required this.id,
    required this.status,
    required this.expiresAt,
  });

  final String id;
  final String status;
  final DateTime expiresAt;

  bool get isAvailable =>
      status == 'pending' && DateTime.now().isBefore(expiresAt);

  factory PublicValidationRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;

    return PublicValidationRequest(
      id: document.id,
      status: data['status'] as String? ?? 'pending',
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
    );
  }
}

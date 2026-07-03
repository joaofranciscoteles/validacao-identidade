import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import '../models/public_validation_request.dart';

class PublicValidationService {
  PublicValidationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<PublicValidationRequest?> findByToken(String token) async {
    final document = await _firestore
        .collection('public_validation_requests')
        .doc(token)
        .get();

    if (!document.exists) {
      return null;
    }

    return PublicValidationRequest.fromFirestore(document);
  }

  Future<void> submitLocation({
    required String token,
    required Position position,
  }) async {
    final privateDocument = _firestore
        .collection('validation_requests')
        .doc(token);
    final publicDocument = _firestore
        .collection('public_validation_requests')
        .doc(token);
    final batch = _firestore.batch();

    batch.update(privateDocument, {
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
      'location': {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
      },
    });

    batch.update(publicDocument, {
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}

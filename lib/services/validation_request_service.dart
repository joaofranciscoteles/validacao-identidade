import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/validation_request.dart';

class ValidationRequestService {
  ValidationRequestService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('validation_requests');

  CollectionReference<Map<String, dynamic>> get _publicRequests =>
      _firestore.collection('public_validation_requests');

  Stream<List<ValidationRequest>> watchMine() {
    final user = _requireUser();

    return _requests.where('ownerId', isEqualTo: user.uid).snapshots().map((
      snapshot,
    ) {
      final requests = snapshot.docs
          .map(ValidationRequest.fromFirestore)
          .toList();
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return requests;
    });
  }

  Future<String> create({Duration validity = const Duration(days: 7)}) async {
    final user = _requireUser();
    final document = _requests.doc();
    final publicDocument = _publicRequests.doc(document.id);
    final expiresAt = Timestamp.fromDate(DateTime.now().add(validity));
    final batch = _firestore.batch();

    batch.set(document, {
      'ownerId': user.uid,
      'ownerEmail': user.email,
      'token': document.id,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': expiresAt,
    });

    batch.set(publicDocument, {
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': expiresAt,
    });

    await batch.commit();
    return document.id;
  }

  Future<void> revoke(String requestId) async {
    final batch = _firestore.batch();
    final privateDocument = _requests.doc(requestId);
    final publicDocument = _publicRequests.doc(requestId);
    final publicSnapshot = await publicDocument.get();

    batch.update(privateDocument, {
      'status': 'revoked',
      'revokedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (publicSnapshot.exists) {
      batch.update(publicDocument, {
        'status': 'revoked',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Future<void> delete(String requestId) async {
    final batch = _firestore.batch();

    batch.delete(_requests.doc(requestId));
    batch.delete(_publicRequests.doc(requestId));

    await batch.commit();
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('É necessário estar autenticado.');
    }
    return user;
  }
}

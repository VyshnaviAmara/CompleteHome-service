import 'package:admin_panel/features/services/models/service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceRepository {
  ServiceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String collectionName = 'services';

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(collectionName);

  Future<List<Service>> fetchServices() async {
    try {
      final snapshot = await _collection.orderBy('name').get();
      return snapshot.docs.map(_documentToService).toList();
    } on FirebaseException catch (error) {
      throw ServiceRepositoryException(
        _messageForFirebaseError('load services', error),
      );
    } catch (error) {
      throw ServiceRepositoryException('Failed to load services: $error');
    }
  }

  Future<void> addService(Service service) async {
    try {
      await _collection.doc(service.id).set(service.toJson());
      await _verifyDocumentExists(service.id);
    } on ServiceRepositoryException {
      rethrow;
    } on FirebaseException catch (error) {
      throw ServiceRepositoryException(
        _messageForFirebaseError('add service', error),
      );
    } catch (error) {
      throw ServiceRepositoryException('Failed to add service: $error');
    }
  }

  Future<void> updateService(Service service) async {
    try {
      await _collection.doc(service.id).set(service.toJson());
      await _verifyDocumentExists(service.id);
    } on ServiceRepositoryException {
      rethrow;
    } on FirebaseException catch (error) {
      throw ServiceRepositoryException(
        _messageForFirebaseError('update service', error),
      );
    } catch (error) {
      throw ServiceRepositoryException('Failed to update service: $error');
    }
  }

  Future<void> deleteService(String id) async {
    try {
      await _collection.doc(id).delete();
    } on FirebaseException catch (error) {
      throw ServiceRepositoryException(
        _messageForFirebaseError('delete service', error),
      );
    } catch (error) {
      throw ServiceRepositoryException('Failed to delete service: $error');
    }
  }

  Future<void> _verifyDocumentExists(String id) async {
    final snapshot = await _collection.doc(id).get(
          const GetOptions(source: Source.server),
        );

    if (!snapshot.exists) {
      throw ServiceRepositoryException(
        'Service was not saved to Firestore. Deploy security rules that allow '
        'read/write on the "$collectionName" collection.',
      );
    }
  }

  String _messageForFirebaseError(String action, FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Failed to $action: permission denied. Update Firestore rules to '
          'allow access to the "$collectionName" collection.';
    }

    return 'Failed to $action: ${error.message ?? error.code}';
  }

  Service _documentToService(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return Service.fromJson({
      'id': doc.id,
      ...doc.data(),
    });
  }
}

class ServiceRepositoryException implements Exception {
  ServiceRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

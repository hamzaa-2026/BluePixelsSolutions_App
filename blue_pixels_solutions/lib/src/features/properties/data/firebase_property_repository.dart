 import 'package:cloud_firestore/cloud_firestore.dart';
 import '../domain/property.dart';
 import '../domain/property_repository.dart';
 import 'property_model.dart';
 class FirebasePropertyRepository implements PropertyRepository {
   final FirebaseFirestore db;
   FirebasePropertyRepository(this.db);
   CollectionReference<Map<String, dynamic>> _col(String tenantId) => db.collection('tenants').doc(tenantId).collection('properties');
   @override
   Stream<List<Property>> watchAll({required String tenantId}) {
     return _col(tenantId).orderBy('createdAt', descending: true).snapshots().map((s) => s.docs.map(PropertyModel.fromDoc).toList());
   }
   @override
   Future<String> create({required String tenantId, required Property property}) async {
     final now = DateTime.now();
     final withTimes = property.copyWith(createdAt: now, updatedAt: now);
     final m = PropertyModel(withTimes);
     final doc = await _col(tenantId).add(m.toMap());
     return doc.id;
   }
   @override
   Future<void> update({required String tenantId, required Property property}) {
     final m = PropertyModel(property.copyWith(updatedAt: DateTime.now()));
     return _col(tenantId).doc(property.id).update(m.toMap());
   }
   @override
   Future<void> delete({required String tenantId, required String id}) {
     return _col(tenantId).doc(id).delete();
   }
   @override
   Future<Property?> getById({required String tenantId, required String id}) async {
     final doc = await _col(tenantId).doc(id).get();
     if (!doc.exists) return null;
     return PropertyModel.fromDoc(doc);
   }
 }

 import '../domain/property.dart';
 abstract class PropertyRepository {
   Stream<List<Property>> watchAll({required String tenantId});
   Future<String> create({required String tenantId, required Property property});
   Future<void> update({required String tenantId, required Property property});
   Future<void> delete({required String tenantId, required String id});
   Future<Property?> getById({required String tenantId, required String id});
 }

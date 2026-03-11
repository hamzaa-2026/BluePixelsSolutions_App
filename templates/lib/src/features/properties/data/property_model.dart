 import 'package:cloud_firestore/cloud_firestore.dart';
 import '../domain/property.dart';
 class PropertyModel {
   final Property entity;
   PropertyModel(this.entity);
   Map<String, dynamic> toMap() {
     return {
       'title': entity.title,
       'type': entity.type,
       'countryCode': entity.countryCode,
       'city': entity.city,
       'area': entity.area,
       'currency': entity.currency,
       'price': entity.price,
       'vatRate': entity.vatRate,
       'totalPrice': entity.totalPrice,
       'status': entity.status,
       'ownerName': entity.ownerName,
       'ownerPhone': entity.ownerPhone,
       'images': entity.images,
       'createdAt': Timestamp.fromDate(entity.createdAt),
       'updatedAt': Timestamp.fromDate(entity.updatedAt),
     };
   }
   static Property fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
     final d = doc.data()!;
     return Property(
       id: doc.id,
       title: d['title'] as String,
       type: d['type'] as String,
       countryCode: d['countryCode'] as String,
       city: d['city'] as String,
       area: d['area'] as String,
       currency: d['currency'] as String,
       price: (d['price'] as num).toDouble(),
       vatRate: (d['vatRate'] as num).toDouble(),
       totalPrice: (d['totalPrice'] as num).toDouble(),
       status: d['status'] as String,
       ownerName: d['ownerName'] as String,
       ownerPhone: d['ownerPhone'] as String,
       images: List<String>.from(d['images'] ?? []),
       createdAt: (d['createdAt'] as Timestamp).toDate(),
       updatedAt: (d['updatedAt'] as Timestamp).toDate(),
     );
   }
 }

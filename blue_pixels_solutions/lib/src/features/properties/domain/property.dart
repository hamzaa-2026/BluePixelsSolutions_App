 class Property {
   final String id;
   final String title;
   final String type;
   final String countryCode;
   final String city;
   final String area;
   final String currency;
   final double price;
   final double vatRate;
   final double totalPrice;
   final String status;
   final String ownerName;
   final String ownerPhone;
   final List<String> images;
   final DateTime createdAt;
   final DateTime updatedAt;
   Property({
     required this.id,
     required this.title,
     required this.type,
     required this.countryCode,
     required this.city,
     required this.area,
     required this.currency,
     required this.price,
     required this.vatRate,
     required this.totalPrice,
     required this.status,
     required this.ownerName,
     required this.ownerPhone,
     required this.images,
     required this.createdAt,
     required this.updatedAt,
   });
   Property copyWith({
     String? id,
     String? title,
     String? type,
     String? countryCode,
     String? city,
     String? area,
     String? currency,
     double? price,
     double? vatRate,
     double? totalPrice,
     String? status,
     String? ownerName,
     String? ownerPhone,
     List<String>? images,
     DateTime? createdAt,
     DateTime? updatedAt,
   }) {
     return Property(
       id: id ?? this.id,
       title: title ?? this.title,
       type: type ?? this.type,
       countryCode: countryCode ?? this.countryCode,
       city: city ?? this.city,
       area: area ?? this.area,
       currency: currency ?? this.currency,
       price: price ?? this.price,
       vatRate: vatRate ?? this.vatRate,
       totalPrice: totalPrice ?? this.totalPrice,
       status: status ?? this.status,
       ownerName: ownerName ?? this.ownerName,
       ownerPhone: ownerPhone ?? this.ownerPhone,
       images: images ?? this.images,
       createdAt: createdAt ?? this.createdAt,
       updatedAt: updatedAt ?? this.updatedAt,
     );
   }
 }

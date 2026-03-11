class Property {
  final String id;
  final String title;
  final String type;
  final String city;
  final String status;
  final double rent;
  Property({
    required this.id,
    required this.title,
    required this.type,
    required this.city,
    required this.status,
    required this.rent,
  });
  factory Property.fromJson(Map<String, dynamic> json) => Property(
        id: '${json['id'] ?? json['Id'] ?? ''}',
        title: '${json['title'] ?? json['name'] ?? ''}',
        type: '${json['type'] ?? ''}',
        city: '${json['city'] ?? ''}',
        status: '${json['status'] ?? ''}',
        rent: (json['rent'] as num? ?? 0).toDouble(),
      );
}

class PropertyAvailability {
  final String propertyId;
  final String propertyName;
  final int totalUnits;
  final int bookedUnits;
  int get availableUnits => totalUnits - bookedUnits;
  PropertyAvailability({
    required this.propertyId,
    required this.propertyName,
    required this.totalUnits,
    required this.bookedUnits,
  });
  factory PropertyAvailability.fromJson(Map<String, dynamic> json) {
    final total = (json['totalUnits'] as num? ?? json['TotalUnits'] as num? ?? 0).toInt();
    final booked = (json['bookedUnits'] as num? ?? json['BookedUnits'] as num? ?? 0).toInt();
    return PropertyAvailability(
      propertyId: '${json['propertyId'] ?? json['PropertyId'] ?? ''}',
      propertyName: '${json['propertyName'] ?? json['PropertyName'] ?? json['title'] ?? ''}',
      totalUnits: total,
      bookedUnits: booked,
    );
  }
}

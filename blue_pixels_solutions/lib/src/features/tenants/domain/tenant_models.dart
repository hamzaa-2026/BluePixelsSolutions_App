class Tenant {
  final String id;
  final String name;
  final String unit;
  final String status;
  final double balance;
  Tenant({required this.id, required this.name, required this.unit, required this.status, required this.balance});
  factory Tenant.fromJson(Map<String, dynamic> json) => Tenant(
        id: '${json['id'] ?? ''}',
        name: '${json['name'] ?? ''}',
        unit: '${json['unit'] ?? ''}',
        status: '${json['status'] ?? ''}',
        balance: (json['balance'] as num? ?? 0).toDouble(),
      );
}

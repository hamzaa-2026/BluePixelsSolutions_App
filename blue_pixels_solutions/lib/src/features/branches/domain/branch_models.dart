class Branch {
  final int id;
  final String name;
  final String code;
  final String address;
  Branch({required this.id, required this.name, required this.code, required this.address});
  factory Branch.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['branchId'] ?? json['Id'] ?? 0;
    final name = json['name'] ?? json['branchName'] ?? json['Branch'] ?? json['title'] ?? 'Branch';
    final code = '${json['code'] ?? json['branchCode'] ?? json['number'] ?? ''}';
    final address = json['address'] ?? json['address1'] ?? json['Address'] ?? '';
    return Branch(id: id is int ? id : int.tryParse('$id') ?? 0, name: '$name', code: code, address: '$address');
  }
}

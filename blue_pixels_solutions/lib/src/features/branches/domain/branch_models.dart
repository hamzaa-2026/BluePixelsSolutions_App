class Branch {
  final int id;
  final String name;
  final String code;
  final String address;
  final String? logo;
  Branch({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    this.logo,
  });
  factory Branch.fromJson(Map<String, dynamic> json) {
    final id = json['Id'] ?? json['id'] ?? json['branchId'] ?? 0;
    final name = json['BranchName'] ?? json['name'] ?? json['branchName'] ?? json['Branch'] ?? json['title'] ?? 'Branch';
    final code = '${json['BranchCode'] ?? json['code'] ?? json['branchCode'] ?? json['number'] ?? ''}';
    final address = json['BranchAddress'] ?? json['address'] ?? json['address1'] ?? json['Address'] ?? '';
    final logo = json['BranchLogo'] ?? json['logo'] ?? json['logoUrl'];
    return Branch(
      id: id is int ? id : int.tryParse('$id') ?? 0,
      name: '$name',
      code: code,
      address: '$address',
      logo: logo != null ? '$logo'.trim() : null,
    );
  }
}

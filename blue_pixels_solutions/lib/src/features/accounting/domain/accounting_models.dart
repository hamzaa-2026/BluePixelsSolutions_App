class LedgerEntry {
  final String id;
  final String description;
  final String date;
  final double amount;
  LedgerEntry({required this.id, required this.description, required this.date, required this.amount});
  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
        id: '${json['id'] ?? ''}',
        description: '${json['description'] ?? ''}',
        date: '${json['date'] ?? ''}',
        amount: (json['amount'] as num? ?? 0).toDouble(),
      );
}

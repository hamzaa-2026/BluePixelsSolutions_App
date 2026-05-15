import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('customer_dashboard_mobile_sample.json has expected envelope', () {
    final file = File('test/fixtures/customer_dashboard_mobile_sample.json');
    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final obj = map['ResponseObject'] as Map<String, dynamic>?;
    expect(obj, isNotNull);
    expect(obj!['Kpis'], isA<List>());
    expect(obj['Chart'], isA<Map<String, dynamic>>());
    expect(obj['RecentSalesInvoices'], isA<List>());
    expect(obj['RecentSaleReceipts'], isA<List>());
    expect(obj['RecentPrInvoices'], isA<List>());
    expect(obj['RecentPrPayments'], isA<List>());
  });
}

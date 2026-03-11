import 'package:flutter/material.dart';
import '../../../ui/widgets/sky_app_bar.dart';
import '../../../ui/widgets/white_card.dart';

class TenantDetailsPage extends StatelessWidget {
  const TenantDetailsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'Tenant Details'),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: const [
          WhiteCard(child: ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Tenant Name'), subtitle: Text('Unit 101 • Active'))),
          SizedBox(height: 12),
          WhiteCard(child: ListTile(title: Text('Balance'), trailing: Text('\$0'))),
          SizedBox(height: 12),
          WhiteCard(child: ListTile(title: Text('Phone'), trailing: Text('+971500000000'))),
        ],
      ),
    );
  }
}

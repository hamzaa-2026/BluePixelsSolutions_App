import 'package:flutter/material.dart';
import '../../../ui/widgets/sky_app_bar.dart';
import '../../../ui/widgets/white_card.dart';
import '../../../ui/widgets/sky_button.dart';
import '../../../ui/widgets/sky_text_field.dart';

class PropertyCreatePage extends StatefulWidget {
  const PropertyCreatePage({super.key});
  @override
  State<PropertyCreatePage> createState() => _PropertyCreatePageState();
}

class _PropertyCreatePageState extends State<PropertyCreatePage> {
  final _title = TextEditingController();
  final _type = TextEditingController();
  final _city = TextEditingController();
  final _rent = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'New Property'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkyTextField(controller: _title, hint: 'Title', icon: Icons.edit),
              const SizedBox(height: 12),
              SkyTextField(controller: _type, hint: 'Type (Apartment, Villa…)', icon: Icons.category),
              const SizedBox(height: 12),
              SkyTextField(controller: _city, hint: 'City', icon: Icons.location_city),
              const SizedBox(height: 12),
              SkyTextField(controller: _rent, hint: 'Monthly Rent', icon: Icons.payments, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              SkyButton(label: 'Save Draft', icon: Icons.save, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

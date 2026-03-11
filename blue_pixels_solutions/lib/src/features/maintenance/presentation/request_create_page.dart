import 'package:flutter/material.dart';
import '../../../ui/widgets/sky_app_bar.dart';
import '../../../ui/widgets/white_card.dart';
import '../../../ui/widgets/sky_button.dart';
import '../../../ui/widgets/sky_text_field.dart';

class MaintenanceRequestCreatePage extends StatefulWidget {
  const MaintenanceRequestCreatePage({super.key});
  @override
  State<MaintenanceRequestCreatePage> createState() => _MaintenanceRequestCreatePageState();
}

class _MaintenanceRequestCreatePageState extends State<MaintenanceRequestCreatePage> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'New Request'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkyTextField(controller: _title, hint: 'Title', icon: Icons.edit),
              const SizedBox(height: 12),
              TextField(
                controller: _desc,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe the issue',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.all(12),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.teal, width: 1.2)),
                ),
              ),
              const SizedBox(height: 16),
              SkyButton(label: 'Submit', icon: Icons.send, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';
import '../../ui/styles/palette.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'Profile & Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            WhiteCard(
              child: Row(
                children: [
                  const CircleAvatar(radius: 28, child: Icon(Icons.person)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('User Name', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('user@example.com', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: SkyPalette.accent),
                    child: const Text('Edit'),
                  )
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Preferences'),
                  const Divider(),
                  SwitchListTile(value: true, onChanged: (_) {}, title: const Text('Enable notifications')),
                  SwitchListTile(value: false, onChanged: (_) {}, title: const Text('Dark mode')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Security'),
                  const Divider(),
                  ListTile(leading: const Icon(Icons.lock_outline), title: const Text('Change password'), onTap: () {}),
                  ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

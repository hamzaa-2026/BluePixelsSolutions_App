import 'package:flutter/material.dart';
import '../../../ui/widgets/sky_app_bar.dart';
import '../../../ui/widgets/white_card.dart';
import '../../../ui/widgets/sky_button.dart';

class MessageComposePage extends StatefulWidget {
  const MessageComposePage({super.key});
  @override
  State<MessageComposePage> createState() => _MessageComposePageState();
}

class _MessageComposePageState extends State<MessageComposePage> {
  final _subject = TextEditingController();
  final _text = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'New Message'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _subject,
                decoration: InputDecoration(
                  hintText: 'Subject',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.teal, width: 1.2)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'Write your message…',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.all(12),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.teal, width: 1.2)),
                ),
              ),
              const SizedBox(height: 16),
              SkyButton(label: 'Send', icon: Icons.send, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

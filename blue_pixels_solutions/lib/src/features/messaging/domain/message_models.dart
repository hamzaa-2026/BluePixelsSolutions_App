class MessageThread {
  final String id;
  final String subject;
  final int unread;
  MessageThread({required this.id, required this.subject, required this.unread});
  factory MessageThread.fromJson(Map<String, dynamic> json) => MessageThread(
        id: '${json['id'] ?? ''}',
        subject: '${json['subject'] ?? ''}',
        unread: json['unread'] ?? 0,
      );
}
class Message {
  final String id;
  final String from;
  final String text;
  final String time;
  Message({required this.id, required this.from, required this.text, required this.time});
  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: '${json['id'] ?? ''}',
        from: '${json['from'] ?? ''}',
        text: '${json['text'] ?? ''}',
        time: '${json['time'] ?? ''}',
      );
}

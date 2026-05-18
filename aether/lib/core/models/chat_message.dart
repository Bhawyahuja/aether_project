class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.author,
    required this.body,
    required this.sentAt,
    required this.isLocalUser,
  });

  final String id;
  final String author;
  final String body;
  final DateTime sentAt;
  final bool isLocalUser;
}

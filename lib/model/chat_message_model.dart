class ChatMessage {
  final String text;
  final bool isUser; // true jika dikirim oleh warga, false jika dikirim oleh AI
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : this.timestamp = timestamp ?? DateTime.now();
}
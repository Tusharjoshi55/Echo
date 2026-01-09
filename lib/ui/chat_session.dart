import 'chat_message.dart';
import 'chat_screen.dart';

class ChatSession {
  final DateTime createdAt;
  final BrainMode mode;
  final List<ChatMessage> messages;

  ChatSession({
    required this.createdAt,
    required this.mode,
    required this.messages,
  });
}

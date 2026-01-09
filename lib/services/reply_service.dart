import '../core/intent.dart';
import 'memory_service.dart';
import 'info_extraction_service.dart';
import 'reminder_service.dart';

class ReplyService {
  static Future<String> generate(
      IntentType intent, String userText) async {
    final memory = MemoryService();

    switch (intent) {
      case IntentType.store:
        final extracted =
        InfoExtractionService.extract(userText);
        await memory.store(extracted);
        return "Stored.";

      case IntentType.recall:
        final result =
        await memory.semanticRecall(userText);

        if (result == null) {
          return "I don’t have anything stored related to that.";
        }

        return result.text;

      case IntentType.remind:
        return await ReminderService().schedule(userText);

      case IntentType.unknown:
      default:
        return "I can only store, recall, or remind.";
    }
  }
}

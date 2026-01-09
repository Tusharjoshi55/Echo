import 'intent.dart';

final Map<IntentType, List<String>> intentExamples = {
  IntentType.store: [
    "store this information",
    "remember this for me",
    "save this data",
  ],
  IntentType.recall: [
    "what did I save",
    "what did I have to do",
    "what did I store",
    "what was my task",
    "what did I have to submit",
  ],

  IntentType.remind: [
    "remind me later",
    "set a reminder",
    "notify me at a time",
  ],
  IntentType.chat: [
    "hello",
    "how are you",
    "what can you do",
  ],
};

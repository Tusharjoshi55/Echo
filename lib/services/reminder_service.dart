import 'dart:async';

class ReminderService {
  static final ReminderService _instance =
  ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  final List<Timer> _timers = [];

  Future<String> schedule(String text) async {
    final parsedTime = _parseTime(text);

    if (parsedTime == null) {
      return "I couldn’t understand when to remind you.";
    }

    final duration = parsedTime.difference(DateTime.now());

    if (duration.isNegative) {
      return "That time is already in the past.";
    }

    _timers.add(
      Timer(duration, () {
        // 🔔 Later: trigger notification / TTS here
        print("🔔 Reminder triggered: $text");
      }),
    );

    return "Reminder set for ${parsedTime.toLocal()}";
  }

  DateTime? _parseTime(String text) {
    final lower = text.toLowerCase();
    final now = DateTime.now();

    if (lower.contains("tomorrow")) {
      return DateTime(now.year, now.month, now.day + 1, 9);
    }

    if (lower.contains("today")) {
      return DateTime(now.year, now.month, now.day, now.hour + 1);
    }

    final match =
    RegExp(r'in (\d+) minutes').firstMatch(lower);
    if (match != null) {
      final minutes = int.parse(match.group(1)!);
      return now.add(Duration(minutes: minutes));
    }

    final timeMatch =
    RegExp(r'at (\d{1,2}):(\d{2})').firstMatch(lower);
    if (timeMatch != null) {
      final hour = int.parse(timeMatch.group(1)!);
      final minute = int.parse(timeMatch.group(2)!);
      return DateTime(
          now.year, now.month, now.day, hour, minute);
    }

    return null;
  }
}

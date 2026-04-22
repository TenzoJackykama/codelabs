import 'package:shared_preferences/shared_preferences.dart';

class LocalCounts {
  static const String futureEventsKey = 'future_events_count';
  static const String futurePeopleKey = 'future_people_count';

  static Future<int> getFutureEventsCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(futureEventsKey) ?? 0;
  }

  static Future<int> getFuturePeopleCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(futurePeopleKey) ?? 0;
  }

  static Future<void> setFutureEventsCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(futureEventsKey, count);
  }

  static Future<void> setFuturePeopleCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(futurePeopleKey, count);
  }

  static Future<void> incrementFutureEvents() async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(futureEventsKey) ?? 0;
    await prefs.setInt(futureEventsKey, current + 1);
  }

  static Future<void> incrementFuturePeople() async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(futurePeopleKey) ?? 0;
    await prefs.setInt(futurePeopleKey, current + 1);
  }

  static Future<void> resetCounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(futureEventsKey, 0);
    await prefs.setInt(futurePeopleKey, 0);
  }
}


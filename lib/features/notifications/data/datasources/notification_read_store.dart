import 'package:shared_preferences/shared_preferences.dart';

/// Which notifications a user has read, kept in the phone's settings (SharedPreferences) per user.
/// Settings outlive log out (which empties the offline database), "Clear cache" and restarts, so a
/// read notification stays read. Only "Clear storage" / reinstalling forgets them.
class NotificationReadStore {
  static const _prefix = 'notifications.read.';

  /// The most ids kept per user; the oldest marks go first (they are long out of the 30-day list).
  static const _max = 1000;

  Future<Set<String>> load(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('$_prefix$userId') ?? const <String>[]).toSet();
  }

  Future<void> save(int userId, Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final list = ids.toList();
    await prefs.setStringList('$_prefix$userId', list.length > _max ? list.sublist(list.length - _max) : list);
  }
}

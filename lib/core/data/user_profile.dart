import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local display name used to greet the explorer and prefill contributions.
class UserProfile extends ChangeNotifier {
  UserProfile._();

  static final UserProfile instance = UserProfile._();
  static const _usernameKey = 'profile_username';

  String _username = '';
  bool _loaded = false;

  String get username => _username;
  bool get hasUsername => _username.isNotEmpty;

  /// Loads the saved username once; storage failures fall back to guest mode.
  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _username = prefs.getString(_usernameKey)?.trim() ?? '';
    } catch (_) {
      _username = '';
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setUsername(String value) async {
    final next = value.trim();
    if (next == _username && _loaded) return;
    _username = next;
    _loaded = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (next.isEmpty) {
        await prefs.remove(_usernameKey);
      } else {
        await prefs.setString(_usernameKey, next);
      }
    } catch (_) {
      // Keep the in-memory name when persistence is unavailable.
    }
  }
}

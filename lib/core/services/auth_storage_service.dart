import 'package:hive_flutter/hive_flutter.dart';

/// UI-layer auth persistence. No real authentication — stores session in Hive.
class AuthStorageService {
  static const String _boxName = 'auth_box';
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyEmail = 'email';
  static const String _keyName = 'name';
  static const String _keyRememberMe = 'remember_me';

  Box<dynamic>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  bool get isLoggedIn => _box?.get(_keyLoggedIn, defaultValue: false) as bool;

  String get userEmail =>
      _box?.get(_keyEmail, defaultValue: '') as String? ?? '';

  String get userName {
    final name = _box?.get(_keyName, defaultValue: '') as String? ?? '';
    if (name.isNotEmpty) return name;
    final email = userEmail;
    if (email.contains('@')) return email.split('@').first;
    return 'User';
  }

  bool get rememberMe =>
      _box?.get(_keyRememberMe, defaultValue: false) as bool? ?? false;

  Future<void> saveLogin({
    required String email,
    required String name,
    required bool rememberMe,
  }) async {
    await _box?.put(_keyLoggedIn, true);
    await _box?.put(_keyEmail, email);
    await _box?.put(_keyName, name);
    await _box?.put(_keyRememberMe, rememberMe);
  }

  Future<void> logout() async {
    await _box?.put(_keyLoggedIn, false);
    if (!rememberMe) {
      await _box?.delete(_keyEmail);
      await _box?.delete(_keyName);
    }
  }
}

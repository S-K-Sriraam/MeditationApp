import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for lightweight key-value persistence of user preferences.
abstract interface class PreferencesStorageService {
  /// Reads a string value for [key], or returns `null` if absent.
  Future<String?> getString(String key);

  /// Stores a string [value] under [key].
  Future<void> setString(String key, String value);

  /// Reads a boolean value for [key], or returns `null` if absent.
  Future<bool?> getBool(String key);

  /// Stores a boolean [value] under [key].
  Future<void> setBool(String key, bool value);

  /// Reads an integer value for [key], or returns `null` if absent.
  Future<int?> getInt(String key);

  /// Stores an integer [value] under [key].
  Future<void> setInt(String key, int value);
}

/// Persistent [PreferencesStorageService] backed by `SharedPreferences`.
class SharedPreferencesStorageService implements PreferencesStorageService {
  /// Creates a [SharedPreferencesStorageService].
  ///
  /// When [_preferences] is omitted, `SharedPreferences.getInstance` is resolved
  /// lazily on first access.
  SharedPreferencesStorageService({this._preferences});

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  @override
  Future<String?> getString(String key) async {
    final prefs = await _getPrefs();
    return prefs.getString(key);
  }

  @override
  Future<void> setString(String key, String value) async {
    final prefs = await _getPrefs();
    await prefs.setString(key, value);
  }

  @override
  Future<bool?> getBool(String key) async {
    final prefs = await _getPrefs();
    return prefs.getBool(key);
  }

  @override
  Future<void> setBool(String key, bool value) async {
    final prefs = await _getPrefs();
    await prefs.setBool(key, value);
  }

  @override
  Future<int?> getInt(String key) async {
    final prefs = await _getPrefs();
    return prefs.getInt(key);
  }

  @override
  Future<void> setInt(String key, int value) async {
    final prefs = await _getPrefs();
    await prefs.setInt(key, value);
  }
}

/// In-memory [PreferencesStorageService] intended for unit and widget tests.
class InMemoryPreferencesStorageService implements PreferencesStorageService {
  /// Creates an [InMemoryPreferencesStorageService] optionally seeded with [initialValues].
  InMemoryPreferencesStorageService({Map<String, Object>? initialValues})
    : _store = Map<String, Object>.from(initialValues ?? const {});

  final Map<String, Object> _store;

  @override
  Future<String?> getString(String key) async {
    final value = _store[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async {
    final value = _store[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  Future<int?> getInt(String key) async {
    final value = _store[key];
    return value is int ? value : null;
  }

  @override
  Future<void> setInt(String key, int value) async {
    _store[key] = value;
  }
}

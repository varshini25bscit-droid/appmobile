import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first key-value storage abstraction for SupplyShare.
class LocalStorageService {
  LocalStorageService._(this._prefs);

  final SharedPreferences? _prefs;
  final Map<String, String> _memoryFallback = <String, String>{};

  static Future<LocalStorageService> create() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return LocalStorageService._(prefs);
    } catch (_) {
      return LocalStorageService.inMemory();
    }
  }

  /// Creates an isolated in-memory storage instance (useful for tests).
  LocalStorageService.inMemory() : _prefs = null;

  String? getString(String key) {
    return _prefs?.getString(key) ?? _memoryFallback[key];
  }

  Future<void> setString(String key, String value) async {
    _memoryFallback[key] = value;
    await _prefs?.setString(key, value);
  }
}

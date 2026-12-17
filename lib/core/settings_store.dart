import 'package:shared_preferences/shared_preferences.dart';

/// Almacén clave-valor para las preferencias del usuario.
///
/// La interfaz permite usar `shared_preferences` en la app y un mapa en
/// memoria en las pruebas.
abstract interface class SettingsStore {
  String? getString(String key);
  bool? getBool(String key);
  Future<void> setString(String key, String value);
  Future<void> setBool(String key, bool value);
  Future<void> remove(String key);
}

/// Implementación persistente sobre `SharedPreferences`.
class SharedPreferencesSettingsStore implements SettingsStore {
  const SharedPreferencesSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

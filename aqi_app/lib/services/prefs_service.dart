import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan preferensi ringan: kota terakhir yang dicari pengguna.
class PrefsService {
  const PrefsService._();

  static const String _keyLastCity = 'last_searched_city';

  static Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCity, city.trim());
  }

  static Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_keyLastCity);
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  static Future<void> clearLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastCity);
  }
}
import '../utils/aqi_level.dart';

/// Representasi satu pembacaan kualitas udara dari endpoint /feed/{kota}/.
class AirQuality {
  const AirQuality({
    required this.cityName,
    required this.aqi,
    required this.pollutants,
    this.dominantPollutant,
    this.updatedAt,
  });

  final String cityName;
  final int aqi;

  /// Nilai per polutan dari objek iaqi (pm25, pm10, o3, no2, so2, co, ...).
  final Map<String, double> pollutants;
  final String? dominantPollutant;
  final DateTime? updatedAt;

  AqiLevel get level => AqiLevel.fromAqi(aqi);

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>?;
    final iaqi = json['iaqi'] as Map<String, dynamic>?;
    final time = json['time'] as Map<String, dynamic>?;

    final pollutants = <String, double>{};
    if (iaqi != null) {
      for (final entry in iaqi.entries) {
        final raw = entry.value;
        final value = raw is Map<String, dynamic> ? raw['v'] : null;
        if (value is num) {
          pollutants[entry.key] = value.toDouble();
        }
      }
    }

    return AirQuality(
      cityName: (city?['name'] as String?)?.trim() ?? 'Tidak diketahui',
      aqi: _parseAqi(json['aqi']),
      pollutants: pollutants,
      dominantPollutant: json['dominentpol'] as String?,
      updatedAt: DateTime.tryParse((time?['iso'] as String?) ?? ''),
    );
  }

  /// WAQI bisa mengirim "-" saat stasiun sedang tidak melaporkan data.
  static int _parseAqi(Object? raw) {
    if (raw is num) return raw.round();
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      if (parsed != null) return parsed;
    }
    throw const FormatException(
      'Stasiun ditemukan, tetapi nilai AQI sedang tidak tersedia.',
    );
  }
}

import 'package:flutter/material.dart';

/// Kategori AQI mengikuti skala US EPA yang dipakai WAQI.
enum AqiLevel {
  baik,
  sedang,
  tidakSehatSensitif,
  tidakSehat,
  sangatTidakSehat,
  berbahaya;

  static AqiLevel fromAqi(int aqi) {
    if (aqi <= 50) return AqiLevel.baik;
    if (aqi <= 100) return AqiLevel.sedang;
    if (aqi <= 150) return AqiLevel.tidakSehatSensitif;
    if (aqi <= 200) return AqiLevel.tidakSehat;
    if (aqi <= 300) return AqiLevel.sangatTidakSehat;
    return AqiLevel.berbahaya;
  }

  String get label => switch (this) {
        AqiLevel.baik => 'Baik',
        AqiLevel.sedang => 'Sedang',
        AqiLevel.tidakSehatSensitif => 'Tidak sehat bagi kelompok sensitif',
        AqiLevel.tidakSehat => 'Tidak sehat',
        AqiLevel.sangatTidakSehat => 'Sangat tidak sehat',
        AqiLevel.berbahaya => 'Berbahaya',
      };

  String get advice => switch (this) {
        AqiLevel.baik => 'Kualitas udara memuaskan. Aktivitas luar ruangan aman.',
        AqiLevel.sedang =>
          'Masih dapat diterima. Kelompok sangat sensitif sebaiknya mengurangi aktivitas berat di luar.',
        AqiLevel.tidakSehatSensitif =>
          'Anak, lansia, dan penderita gangguan pernapasan sebaiknya membatasi aktivitas luar ruangan.',
        AqiLevel.tidakSehat =>
          'Kurangi aktivitas di luar ruangan dan gunakan masker bila perlu keluar.',
        AqiLevel.sangatTidakSehat =>
          'Hindari aktivitas luar ruangan. Tutup jendela dan gunakan penyaring udara.',
        AqiLevel.berbahaya =>
          'Peringatan kesehatan darurat. Seluruh warga sebaiknya tetap berada di dalam ruangan.',
      };

  Color get color => switch (this) {
        AqiLevel.baik => const Color(0xFF009966),
        AqiLevel.sedang => const Color(0xFFBFA000),
        AqiLevel.tidakSehatSensitif => const Color(0xFFFF7E00),
        AqiLevel.tidakSehat => const Color(0xFFCC0033),
        AqiLevel.sangatTidakSehat => const Color(0xFF660099),
        AqiLevel.berbahaya => const Color(0xFF7E0023),
      };

  /// Versi lembut dari [color] untuk latar belakang kartu dan chip.
  Color get softColor => switch (this) {
        AqiLevel.baik => const Color(0xFFE3F5EF),
        AqiLevel.sedang => const Color(0xFFFBF3D8),
        AqiLevel.tidakSehatSensitif => const Color(0xFFFFEBD9),
        AqiLevel.tidakSehat => const Color(0xFFFBE0E6),
        AqiLevel.sangatTidakSehat => const Color(0xFFF0E4F7),
        AqiLevel.berbahaya => const Color(0xFFF3DCE0),
      };
}

/// Format tanggal sederhana tanpa dependensi tambahan (tanpa paket intl).
String formatDateTime(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final day = local.day.toString().padLeft(2, '0');
  final month = months[local.month - 1];
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day $month ${local.year}, $hour:$minute';
}

/// Nama polutan agar lebih mudah dibaca di UI.
String prettyPollutant(String code) => switch (code) {
      'pm25' => 'PM2.5',
      'pm10' => 'PM10',
      'o3' => 'Ozon (O3)',
      'no2' => 'NO2',
      'so2' => 'SO2',
      'co' => 'CO',
      't' => 'Suhu',
      'h' => 'Kelembapan',
      'w' => 'Angin',
      'p' => 'Tekanan',
      'dew' => 'Titik embun',
      _ => code.toUpperCase(),
    };

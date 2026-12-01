Aplikasi Flutter untuk memeriksa indeks kualitas udara (AQI) sebuah kota secara real-time.

Fitur
1. Pencarian AQI per kota melalui REST API World Air Quality Index (WAQI)
2. Kategori AQI (Baik sampai Berbahaya) lengkap dengan warna dan saran kesehatan
3. Rincian polutan: PM2.5, PM10, suhu, kelembapan, tekanan, angin, titik embun
4. Pesan error spesifik per penyebab: tidak ada koneksi, timeout, kota tidak ditemukan, token tidak valid, kuota habis
5. Kota terakhir dipulihkan otomatis saat aplikasi dibuka (SharedPreferences)
6. Riwayat pencarian tersimpan permanen, dapat dibuka ulang dan dihapus per item dengan geser ke kiri (SQLite)
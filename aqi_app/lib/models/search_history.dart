/// Satu baris tabel search_history di SQLite.
class SearchHistory {
  const SearchHistory({
    required this.keyword,
    required this.city,
    required this.aqi,
    required this.category,
    required this.searchedAt,
    this.id,
  });

  final int? id;

  /// Kata kunci yang diketik pengguna, dipakai untuk mencari ulang.
  final String keyword;

  /// Nama stasiun dari API, dipakai untuk ditampilkan.
  final String city;
  final int aqi;
  final String category;
  final DateTime searchedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'keyword': keyword,
        'city': city,
        'aqi': aqi,
        'category': category,
        'searched_at': searchedAt.toIso8601String(),
      };

  factory SearchHistory.fromMap(Map<String, Object?> map) {
    final city = map['city'] as String;
    final keyword = map['keyword'] as String?;

    return SearchHistory(
      id: map['id'] as int?,
      // Baris lama hasil migrasi punya keyword kosong; pakai city sebagai cadangan.
      keyword: (keyword == null || keyword.isEmpty) ? city : keyword,
      city: city,
      aqi: map['aqi'] as int,
      category: map['category'] as String,
      searchedAt:
          DateTime.tryParse(map['searched_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
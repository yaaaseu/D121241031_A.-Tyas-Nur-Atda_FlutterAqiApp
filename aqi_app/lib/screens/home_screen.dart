import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../models/search_history.dart';
import '../services/aqi_api_service.dart';
import '../services/history_repository.dart';
import '../services/prefs_service.dart';
import '../widgets/aqi_card.dart';
import '../widgets/state_views.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final AqiApiService _api = AqiApiService();

  /// Future disimpan di state, BUKAN dibuat di dalam build(),
  /// supaya setiap rebuild tidak memicu request baru ke server.
  Future<AirQuality>? _future;

  @override
  void initState() {
    super.initState();
    _restoreLastCity();
  }

  @override
  void dispose() {
    _controller.dispose();
    _api.dispose();
    super.dispose();
  }

  /// Membaca kota terakhir dari SharedPreferences saat aplikasi dibuka.
  Future<void> _restoreLastCity() async {
    final lastCity = await PrefsService.getLastCity();
    if (lastCity == null || !mounted) return;
    _controller.text = lastCity;
    _search(lastCity);
  }

  void _search(String city) {
    final keyword = city.trim();
    if (keyword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama kota terlebih dahulu.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _future = _loadAndPersist(keyword);
    });
  }

  /// Satu alur: ambil data, simpan preferensi, catat riwayat.
    /// Satu alur: ambil data, simpan preferensi, catat riwayat.
  Future<AirQuality> _loadAndPersist(String city) async {
    final result = await _api.fetchByCity(city);

    await PrefsService.saveLastCity(city);
    await HistoryRepository.instance.add(
      SearchHistory(
        keyword: city,            // yang diketik pengguna
        city: result.cityName,    // yang ditampilkan
        aqi: result.aqi,
        category: result.level.label,
        searchedAt: DateTime.now(),
      ),
    );

    return result;
  }

  Future<void> _openHistory() async {
    final selectedCity = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
    if (selectedCity == null || !mounted) return;
    _controller.text = selectedCity;
    _search(selectedCity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Kualitas Udara'),
        actions: [
          IconButton(
            tooltip: 'Riwayat pencarian',
            onPressed: _openHistory,
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Nama kota, misalnya: makassar',
                prefixIcon: const Icon(Icons.location_city_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Cari',
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => _search(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            // Inti dari kriteria Asynchronous UI:
            // satu widget menangani tiga state sekaligus.
            child: FutureBuilder<AirQuality>(
              future: _future,
              builder: (context, snapshot) {
                if (_future == null) {
                  return const EmptyView();
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: () => _search(_controller.text),
                  );
                }
                if (snapshot.hasData) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      _search(_controller.text);
                      try {
                        await _future;
                      } catch (_) {
                        // Error sudah ditampilkan oleh FutureBuilder.
                      }
                    },
                    child: AqiCard(data: snapshot.data!),
                  );
                }
                return const EmptyView();
              },
            ),
          ),
        ],
      ),
    );
  }
}
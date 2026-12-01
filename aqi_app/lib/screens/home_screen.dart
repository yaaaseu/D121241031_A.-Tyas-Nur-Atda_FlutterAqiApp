import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../services/aqi_api_service.dart';
import '../services/prefs_service.dart';
import '../widgets/aqi_card.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final AqiApiService _api = AqiApiService();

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

  /// Kota hanya disimpan bila pengambilan datanya berhasil.
  Future<AirQuality> _loadAndPersist(String city) async {
    final result = await _api.fetchByCity(city);
    await PrefsService.saveLastCity(city);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Kualitas Udara')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Nama kota, misalnya: maros',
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
                  return AqiCard(data: snapshot.data!);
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
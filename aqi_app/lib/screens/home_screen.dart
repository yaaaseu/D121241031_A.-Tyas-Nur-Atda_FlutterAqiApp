import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../services/aqi_api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AqiApiService _api = AqiApiService();

  /// Future disimpan di state, BUKAN dibuat di dalam build().
  late Future<AirQuality> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchByCity('maros');
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cek Kualitas Udara')),
      body: FutureBuilder<AirQuality>(
        future: _future,
        builder: (context, snapshot) {
          // 1. State LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. State ERROR
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // 3. State SUCCESS
          final data = snapshot.data!;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(data.cityName),
                Text(
                  '${data.aqi}',
                  style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
                ),
                Text(data.level.label),
              ],
            ),
          );
        },
      ),
    );
  }
}

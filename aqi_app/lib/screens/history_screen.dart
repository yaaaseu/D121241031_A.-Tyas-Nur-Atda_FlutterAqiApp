import 'package:flutter/material.dart';

import '../models/search_history.dart';
import '../services/history_repository.dart';
import '../utils/aqi_level.dart';
import '../utils/formatters.dart';

/// Menampilkan isi tabel SQLite search_history.
/// Mengembalikan nama kota yang dipilih ke HomeScreen lewat Navigator.pop.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<SearchHistory>> _future;

  @override
  void initState() {
    super.initState();
    _future = HistoryRepository.instance.findAll();
  }

  void _reload() {
    setState(() {
      _future = HistoryRepository.instance.findAll();
    });
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus seluruh riwayat?'),
        content: const Text('Semua catatan pencarian akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await HistoryRepository.instance.clear();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pencarian'),
        actions: [
          IconButton(
            tooltip: 'Hapus semua',
            onPressed: _clearAll,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<SearchHistory>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal membaca database: ${snapshot.error}'));
          }

          final items = snapshot.data ?? const <SearchHistory>[];
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada riwayat. Lakukan pencarian terlebih dahulu.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              final level = AqiLevel.fromAqi(item.aqi);

              return Dismissible(
                key: ValueKey(item.id ?? item.city),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const Icon(Icons.delete_outline_rounded),
                ),
                onDismissed: (_) async {
                  if (item.id != null) {
                    await HistoryRepository.instance.delete(item.id!);
                  }
                  _reload();
                },
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: level.softColor,
                    child: Text(
                      '${item.aqi}',
                      style: TextStyle(
                        color: level.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  title: Text(item.city),
                  subtitle: Text(
                    '${item.category} - ${formatDateTime(item.searchedAt)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pop(item.keyword),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
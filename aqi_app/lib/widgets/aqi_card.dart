import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../utils/formatters.dart';

/// Kartu hasil berisi angka AQI, kategori, dan rincian polutan.
class AqiCard extends StatelessWidget {
  const AqiCard({super.key, required this.data});

  final AirQuality data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = data.level;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: level.softColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: level.color, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                data.cityName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${data.aqi}',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: level.color,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              Text(
                'AQI (US EPA)',
                style: theme.textTheme.labelMedium?.copyWith(color: level.color),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: level.color,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  level.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                level.advice,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (data.dominantPollutant != null)
          _InfoTile(
            icon: Icons.science_outlined,
            label: 'Polutan dominan',
            value: prettyPollutant(data.dominantPollutant!),
          ),
        if (data.updatedAt != null)
          _InfoTile(
            icon: Icons.schedule_rounded,
            label: 'Pembaruan terakhir',
            value: formatDateTime(data.updatedAt!),
          ),
        if (data.pollutants.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Rincian pengukuran', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: data.pollutants.entries
                .map((entry) => _MeasureChip(
                      label: prettyPollutant(entry.key),
                      value: entry.value,
                    ))
                .toList(),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Sumber data: World Air Quality Index Project (waqi.info).',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MeasureChip extends StatelessWidget {
  const _MeasureChip({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

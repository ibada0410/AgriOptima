/// Soil report: gauges with uncertainty, plain-language advice and a map layer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/map.dart';

/// Gauge scale per soil property.
const Map<String, (double, double, int, String, Color)> _scales = {
  'ph': (5.5, 10.0, 1, '', Color(0xFF6A5ACD)),
  'nitrogen_pct': (0.0, 0.1, 3, '%', Color(0xFF2E7D32)),
  'moisture_pct': (0.0, 35.0, 1, '%', Color(0xFF0277BD)),
};

double _cellValue(GridCell c, String layer) => switch (layer) {
  'ph' => c.ph,
  'nitrogen_pct' => c.nitrogenPct,
  _ => c.moisturePct,
};

class SoilScreen extends ConsumerWidget {
  const SoilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AgriScaffold(
      title: context.l10n.soilReport,
      body: WithFarm(builder: (farm) => _SoilBody(farm: farm)),
    );
  }
}

class _SoilBody extends ConsumerStatefulWidget {
  const _SoilBody({required this.farm});

  final Farm farm;

  @override
  ConsumerState<_SoilBody> createState() => _SoilBodyState();
}

class _SoilBodyState extends ConsumerState<_SoilBody> {
  String? _layer;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final farm = widget.farm;
    final point = (lat: farm.lat, lon: farm.lon);
    final soil = ref.watch(soilProvider(point));
    return PageList(
      onRefresh: () => ref.refresh(soilProvider(point).future),
      children: [
        FarmPicker(farm: farm),
        CachedView<SoilReport>(
          value: soil,
          onRetry: () => ref.invalidate(soilProvider(point)),
          builder: (result) {
            final report = result.data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LastUpdated(result),
                if (report.outsideSampledArea)
                  Card(
                    color: context.colors.errorContainer,
                    child: ListTile(leading: const Icon(Icons.warning_amber), title: Text(l.outsideArea)),
                  ),
                for (final entry in _scales.entries)
                  if (report.values[entry.key] case final value?)
                    SectionCard(
                      child: Column(
                        children: [
                          Gauge(
                            value: value.value,
                            std: value.std,
                            min: entry.value.$1,
                            max: entry.value.$2,
                            digits: entry.value.$3,
                            unit: entry.value.$4,
                            color: entry.value.$5,
                            label: l.soilTarget(entry.key),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l.soilCategory(value.category, value.interpretation),
                            textAlign: TextAlign.center,
                            style: context.text.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                Text(l.nearestSample(report.nearestSampleKm.toStringAsFixed(0)), style: context.text.bodySmall),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        SectionCard(
          title: l.mapLayer,
          icon: Icons.layers_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l.layerOff),
                    selected: _layer == null,
                    onSelected: (_) => setState(() => _layer = null),
                  ),
                  for (final key in _scales.keys)
                    ChoiceChip(
                      key: Key('layer-$key'),
                      label: Text(l.soilTarget(key)),
                      selected: _layer == key,
                      onSelected: (_) => setState(() => _layer = key),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(height: mapHeight(context, 360), child: _map(farm)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _map(Farm farm) {
    final position = LatLng(farm.lat, farm.lon);
    final marker = MarkerLayer(markers: [pinMarker(position)]);
    final layer = _layer;
    if (layer == null) {
      return AgriMap(key: ValueKey('plain-${farm.id}'), center: position, zoom: 11, layers: [marker]);
    }
    final grid = ref.watch(soilGridProvider(null));
    return CachedView<SoilGrid>(
      value: grid,
      onRetry: () => ref.invalidate(soilGridProvider(null)),
      compact: true,
      builder: (result) {
        final data = result.data;
        final values = [for (final c in data.cells) _cellValue(c, layer)];
        final low = values.reduce((a, b) => a < b ? a : b);
        final high = values.reduce((a, b) => a > b ? a : b);
        Color shade(double v) =>
            Color.lerp(const Color(0xFFFFF59D), _scales[layer]!.$5, (v - low) / (high - low + 1e-12))!;
        final dy = data.latStep / 2, dx = data.lonStep / 2;
        return Column(
          children: [
            Expanded(
              child: AgriMap(
                key: const Key('soil-heatmap'),
                zoom: 5.6,
                layers: [
                  PolygonLayer(
                    polygons: [
                      for (final c in data.cells)
                        Polygon(
                          points: [
                            LatLng(c.lat - dy, c.lon - dx),
                            LatLng(c.lat - dy, c.lon + dx),
                            LatLng(c.lat + dy, c.lon + dx),
                            LatLng(c.lat + dy, c.lon - dx),
                          ],
                          // cells far from any sample are drawn fainter
                          color: shade(_cellValue(c, layer)).withValues(alpha: c.insideSampledArea ? 0.6 : 0.25),
                        ),
                    ],
                  ),
                  marker,
                ],
              ),
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Text(low.toStringAsFixed(_scales[layer]!.$3)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(gradient: LinearGradient(colors: [shade(low), shade(high)])),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(high.toStringAsFixed(_scales[layer]!.$3)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

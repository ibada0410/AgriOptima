/// Crop recommendation: ranked crops, yield ranges and the SHAP "why".
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/units.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';

String yieldUnitName(AppLocalizations l, YieldUnit unit) =>
    unit == YieldUnit.maundPerAcre ? l.maundPerAcre : l.tonnePerHectare;

Band convertBand(Band b, YieldUnit unit) =>
    Band(low: convertYield(b.low, unit), median: convertYield(b.median, unit), high: convertYield(b.high, unit));

class CropsScreen extends ConsumerWidget {
  const CropsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AgriScaffold(
      title: context.l10n.cropAdvice,
      showSettings: true,
      body: WithFarm(
        builder: (farm) {
          final l = context.l10n;
          final unit = ref.watch(settingsProvider.select((s) => s.yieldUnit));
          final point = (lat: farm.lat, lon: farm.lon);
          return PageList(
            onRefresh: () => ref.refresh(suitabilityProvider(point).future),
            children: [
              FarmPicker(farm: farm),
              CachedView<Suitability>(
                value: ref.watch(suitabilityProvider(point)),
                onRetry: () => ref.invalidate(suitabilityProvider(point)),
                builder: (result) {
                  final data = result.data;
                  if (data.crops.isEmpty) return Text(l.noData);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LastUpdated(result),
                      Text(l.forecastFor('${data.forecastYear}'), style: context.text.titleMedium),
                      Text(l.suitabilityHelp, style: context.text.bodySmall),
                      const SizedBox(height: 8),
                      for (final crop in data.crops) _CropCard(crop: crop, unit: unit),
                      // One chart per crop: yields differ far too much (cotton vs sugarcane) for one axis.
                      SectionCard(
                        title: '${l.yieldRange} (${yieldUnitName(l, unit)})',
                        child: Column(
                          children: [
                            for (final group in _comparableGroups(data.crops))
                              YieldRangeChart(
                                bands: [for (final c in group) convertBand(c.yieldTHa, unit)],
                                labels: [for (final c in group) l.cropName(c.crop)],
                                colors: [for (final c in group) cropColors[c.crop] ?? leafGreen],
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Crops whose yields are within a factor of eight share a chart.
List<List<CropSuitability>> _comparableGroups(List<CropSuitability> crops) {
  final sorted = [...crops]..sort((a, b) => a.yieldTHa.median.compareTo(b.yieldTHa.median));
  final groups = <List<CropSuitability>>[];
  for (final crop in sorted) {
    if (groups.isEmpty || crop.yieldTHa.median > groups.last.first.yieldTHa.median * 8) groups.add([]);
    groups.last.add(crop);
  }
  return groups;
}

class _CropCard extends StatelessWidget {
  const _CropCard({required this.crop, required this.unit});

  final CropSuitability crop;
  final YieldUnit unit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final band = convertBand(crop.yieldTHa, unit);
    final color = cropColors[crop.crop] ?? leafGreen;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('crop-${crop.crop}'),
        onTap: () => context.push('/crop/${crop.crop}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(backgroundColor: color, foregroundColor: Colors.white, child: Text('${crop.rank}')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.cropName(crop.crop), style: context.text.titleLarge),
                        Text(l.seasonName(crop.season), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Chip(label: Text(l.rating(crop.rating))),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 10),
              SuitabilityBar(index: crop.suitabilityIndex, color: color),
              const SizedBox(height: 6),
              Text('${l.suitability}: ${crop.suitabilityIndex.toStringAsFixed(2)}'),
              Text(
                '${l.expected}: ${formatNumber(band.median)} ${yieldUnitName(l, unit)} '
                '(${formatNumber(band.low)} - ${formatNumber(band.high)})',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CropDetailScreen extends ConsumerWidget {
  const CropDetailScreen({super.key, required this.crop});

  final String crop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AgriScaffold(
      title: context.l10n.cropName(crop),
      body: WithFarm(
        builder: (farm) {
          final l = context.l10n;
          final unit = ref.watch(settingsProvider.select((s) => s.yieldUnit));
          final key = (crop: crop, lat: farm.lat, lon: farm.lon);
          return PageList(
            children: [
              CachedView<YieldForecast>(
                value: ref.watch(forecastProvider(key)),
                onRetry: () => ref.invalidate(forecastProvider(key)),
                builder: (result) {
                  final f = result.data;
                  String shown(double tHa) => formatNumber(convertYield(tHa, unit));
                  String amount(double tHa) {
                    final value = convertYield(tHa.abs(), unit);
                    return '${value.toStringAsFixed(value >= 1 ? 1 : 2)} ${yieldUnitName(l, unit)}';
                  }

                  Widget figure(String label, double value, TextStyle? style) => Expanded(
                    child: Column(
                      children: [
                        Text(label, style: context.text.labelMedium),
                        Text(shown(value), textDirection: TextDirection.ltr, style: style),
                      ],
                    ),
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LastUpdated(result),
                      SectionCard(
                        title: '${l.forecastFor('${f.year}')} (${yieldUnitName(l, unit)})',
                        child: Column(
                          children: [
                            Row(
                              children: [
                                figure(l.low, f.low, context.text.titleLarge),
                                figure(
                                  l.expected,
                                  f.median,
                                  context.text.headlineMedium?.copyWith(color: context.colors.primary),
                                ),
                                figure(l.high, f.high, context.text.titleLarge),
                              ],
                            ),
                            YieldRangeChart(
                              bands: [convertBand(Band(low: f.low, median: f.median, high: f.high), unit)],
                              labels: [l.cropName(crop)],
                              colors: [cropColors[crop] ?? leafGreen],
                            ),
                          ],
                        ),
                      ),
                      if (f.warnings.isNotEmpty)
                        SectionCard(
                          key: const Key('forecast-warnings'),
                          title: l.warningsTitle,
                          icon: Icons.warning_amber_rounded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in f.warnings)
                                Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $line')),
                            ],
                          ),
                        ),
                      SectionCard(
                        title: l.whyTitle,
                        icon: Icons.help_outline,
                        child: ContributionBars(
                          values: [for (final d in f.drivers) d.contributionTHa],
                          sentences: [
                            for (final d in f.drivers)
                              d.contributionTHa >= 0
                                  ? l.driverRaised(l.feature(d.feature, d.label), amount(d.contributionTHa))
                                  : l.driverLowered(l.feature(d.feature, d.label), amount(d.contributionTHa)),
                          ],
                        ),
                      ),
                      SectionCard(
                        title: l.inputsUsed,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final line in [f.featureSource.climate, f.featureSource.soil, f.featureSource.lags])
                              Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $line')),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

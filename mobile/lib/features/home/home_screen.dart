/// Dashboard: my farms plus soil, best crop and best mandi price cards.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/units.dart';
import '../../data/repository.dart';
import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final farms = ref.watch(farmsProvider);
    final name = ref.watch(authProvider).name;
    return AgriScaffold(
      title: l.appTitle,
      showSettings: true,
      body: CachedView<List<Farm>>(
        value: farms,
        onRetry: () => ref.invalidate(farmsProvider),
        builder: (result) {
          final selected = ref.watch(selectedFarmProvider).value;
          if (selected == null) return const NoFarm();
          return PageList(
            onRefresh: () async {
              ref
                ..invalidate(farmsProvider)
                ..invalidate(soilProvider)
                ..invalidate(suitabilityProvider)
                ..invalidate(pricesProvider);
              await ref.read(farmsProvider.future);
            },
            children: [
              Reveal(
                child: _HomeHero(name: name, farm: selected, result: result),
              ),
              const Reveal(delay: 1, child: _QuickActions()),
              Reveal(delay: 2, child: _SoilCard(farm: selected)),
              Reveal(delay: 3, child: _BestCropCard(farm: selected)),
              const Reveal(delay: 4, child: _BestPriceCard()),
              const SizedBox(height: 10),
              // wraps onto two lines on narrow phones with large text
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l.myFarms, style: context.text.titleLarge),
                  TextButton.icon(
                    key: const Key('add-farm'),
                    onPressed: () => context.push('/farm'),
                    icon: const Icon(Icons.add),
                    label: Text(l.addFarm),
                  ),
                ],
              ),
              for (final farm in result.data) _FarmTile(farm: farm, selected: farm.id == selected.id),
            ],
          );
        },
      ),
    );
  }
}

class _FarmTile extends ConsumerWidget {
  const _FarmTile({required this.farm, required this.selected});

  final Farm farm;
  final bool selected;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteFarm),
        content: Text(l.deleteConfirm(farm.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.delete)),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await ref.read(repositoryProvider).deleteFarm(farm.id);
      ref.invalidate(farmsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(l, e))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final unit = ref.watch(settingsProvider.select((s) => s.areaUnit));
    final area =
        '${formatNumber(areaFromAcres(farm.acreage, unit))} '
        '${unit == AreaUnit.acre ? l.acre : l.hectare}';
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(
          color: selected ? context.colors.primary : context.colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        key: Key('farm-${farm.id}'),
        selected: selected,
        leading: IconTile(icon: selected ? Icons.check_circle : Icons.grass, size: 42),
        title: Text(farm.name),
        subtitle: Text('$area · ${l.nearDistrict(l.district(farm.nearestDistrict))}'),
        onTap: () => ref.read(selectedFarmIdProvider.notifier).select(farm.id),
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'edit' ? context.push('/farm', extra: farm) : _delete(context, ref),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'edit', child: Text(l.editFarm)),
            PopupMenuItem(value: 'delete', child: Text(l.deleteFarm)),
          ],
        ),
      ),
    );
  }
}

/// A dashboard card around one cached request.
class _QuickCard<T> extends StatelessWidget {
  const _QuickCard({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.onRetry,
    required this.onTap,
    required this.builder,
  });

  final String title;
  final IconData icon;
  final AsyncValue<Cached<T>> value;
  final VoidCallback onRetry, onTap;
  final Widget Function(T) builder;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: title,
    icon: icon,
    onTap: onTap,
    child: CachedView<T>(
      value: value,
      onRetry: onRetry,
      compact: true,
      builder: (r) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [builder(r.data), if (r.fromCache) LastUpdated(r)],
      ),
    ),
  );
}

class _SoilCard extends ConsumerWidget {
  const _SoilCard({required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final point = (lat: farm.lat, lon: farm.lon);
    return _QuickCard<SoilReport>(
      key: const Key('soil-card'),
      title: l.soilHealth,
      icon: Icons.water_drop_outlined,
      value: ref.watch(soilProvider(point)),
      onRetry: () => ref.invalidate(soilProvider(point)),
      onTap: () => context.push('/soil'),
      builder: (soil) {
        final ph = soil.values['ph']!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l.soil_ph}: ${ph.value.toStringAsFixed(1)}', style: context.text.headlineSmall),
            Text(l.soilCategory(ph.category, ph.interpretation)),
          ],
        );
      },
    );
  }
}

class _BestCropCard extends ConsumerWidget {
  const _BestCropCard({required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final unit = ref.watch(settingsProvider.select((s) => s.yieldUnit));
    final season = seasonFor(ref.watch(clockProvider)());
    final point = (lat: farm.lat, lon: farm.lon);
    return _QuickCard<Suitability>(
      key: const Key('crop-card'),
      title: l.bestCropSeason,
      icon: Icons.eco_outlined,
      value: ref.watch(suitabilityProvider(point)),
      onRetry: () => ref.invalidate(suitabilityProvider(point)),
      onTap: () => context.go('/crops'),
      builder: (data) {
        final best = data.crops.where((c) => c.season == season).firstOrNull;
        if (best == null) return Text(l.noData);
        final unitName = unit == YieldUnit.maundPerAcre ? l.maundPerAcre : l.tonnePerHectare;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.cropName(best.crop), style: context.text.headlineSmall),
            Text('${l.seasonName(season)} · ${l.rating(best.rating)}'),
            Text('${l.expected}: ${formatNumber(convertYield(best.yieldTHa.median, unit))} $unitName'),
          ],
        );
      },
    );
  }
}

class _BestPriceCard extends ConsumerWidget {
  const _BestPriceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // the main staple of the current season
    final crop = seasonFor(ref.watch(clockProvider)()) == 'rabi' ? 'wheat' : 'rice';
    return _QuickCard<MarketPrices>(
      key: const Key('price-card'),
      title: l.bestPriceToday,
      icon: Icons.storefront_outlined,
      value: ref.watch(pricesProvider(crop)),
      onRetry: () => ref.invalidate(pricesProvider(crop)),
      onTap: () => context.go('/prices'),
      builder: (prices) {
        final best = prices.latest.firstOrNull;
        if (best == null) return Text(l.noPrices);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l.cropName(crop)}: ${l.pricePerMaund(formatMoney(best.pricePkrPer40kg))}',
              style: context.text.headlineSmall,
            ),
            Text(l.mandiName(best.mandi)),
            Text(l.priceAsOf(best.date.toIso8601String().substring(0, 10)), style: context.text.bodySmall),
          ],
        );
      },
    );
  }
}

/// Greeting, the selected farm in one line and the "last updated" time, on the field motif.
class _HomeHero extends ConsumerWidget {
  const _HomeHero({required this.name, required this.farm, required this.result});

  final String name;
  final Farm farm;
  final Cached<List<Farm>> result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final unit = ref.watch(settingsProvider.select((s) => s.areaUnit));
    final area = '${formatNumber(areaFromAcres(farm.acreage, unit))} ${unit == AreaUnit.acre ? l.acre : l.hectare}';
    final season = seasonFor(ref.watch(clockProvider)());
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.agriculture, onDark: true, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatChip(label: l.seasonName(season), icon: Icons.wb_sunny_outlined, onDark: true),
                    StatChip(label: area, icon: Icons.crop_square, onDark: true),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (name.isNotEmpty)
            Text(l.greeting(name), style: context.text.headlineMedium?.copyWith(color: Colors.white, fontSize: 30)),
          const SizedBox(height: 4),
          Text(l.homeHeroLine, style: context.text.bodyLarge?.copyWith(color: const Color(0xFFCFE3C8))),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18, color: freshLime),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.nearDistrict(l.district(farm.nearestDistrict)),
                  style: context.text.titleSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          LastUpdated(result, onDark: true),
        ],
      ),
    );
  }
}

/// Six big shortcuts, two rows of three.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (const Key('quick-soil'), Icons.water_drop_outlined, l.quickSoil, sky, () => context.push('/soil')),
      (const Key('quick-crops'), Icons.eco_outlined, l.navCrops, leafGreen, () => context.go('/crops')),
      (const Key('quick-plan'), Icons.pie_chart_outline, l.navPlan, wheatGold, () => context.go('/plan')),
      (const Key('quick-sell'), Icons.local_shipping_outlined, l.navSell, clay, () => context.go('/sell')),
      (const Key('open-mandi'), Icons.gavel, l.mandiTitle, const Color(0xFF7E57C2), () => context.push('/mandi')),
      (const Key('quick-prices'), Icons.storefront_outlined, l.navPrices, soilBrown, () => context.go('/prices')),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 2 * 10) / 3;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (key, icon, label, color, onTap) in items)
                SizedBox(
                  width: width,
                  child: Material(
                    color: context.colors.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Radii.lg),
                      side: BorderSide(color: context.colors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: key,
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                        child: Column(
                          children: [
                            IconTile(icon: icon, color: color, size: 46),
                            const SizedBox(height: 10),
                            Text(
                              label,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

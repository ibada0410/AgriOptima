/// Mandi price history per crop and market.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/units.dart';
import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../sell/sell_screen.dart' show sellableCrops;

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  String _crop = 'wheat';
  String? _mandi; // null = the market with the best price

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AgriScaffold(
      title: l.marketTitle,
      showSettings: true,
      body: PageList(
        onRefresh: () => ref.refresh(pricesProvider(_crop).future),
        children: [
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: const Key('price-crop'),
            initialValue: _crop,
            decoration: InputDecoration(labelText: l.crop, prefixIcon: const Icon(Icons.eco_outlined)),
            isExpanded: true,
            items: [
              for (final c in sellableCrops)
                DropdownMenuItem(
                  value: c,
                  child: Text(l.cropName(c), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (c) => setState(() {
              _crop = c!;
              _mandi = null;
            }),
          ),
          const SizedBox(height: 10),
          CachedView<MarketPrices>(
            value: ref.watch(pricesProvider(_crop)),
            onRetry: () => ref.invalidate(pricesProvider(_crop)),
            builder: (result) {
              final data = result.data;
              if (data.series.isEmpty || data.latest.isEmpty) {
                return EmptyState(icon: Icons.storefront_outlined, title: l.noPrices);
              }
              final selected =
                  data.series.where((s) => s.mandi == _mandi).firstOrNull ??
                  data.series.firstWhere((s) => s.mandi == data.latest.first.mandi, orElse: () => data.series.first);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LastUpdated(result),
                  DropdownButtonFormField<String>(
                    key: ValueKey('price-mandi-$_crop-${selected.mandi}'),
                    initialValue: selected.mandi,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.market, prefixIcon: const Icon(Icons.storefront_outlined)),
                    items: [
                      for (final s in data.series)
                        DropdownMenuItem(
                          value: s.mandi,
                          child: Text(l.mandiName(s.mandi), overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (m) => setState(() => _mandi = m),
                  ),
                  const SizedBox(height: 8),
                  SectionCard(
                    title: l.priceChartTitle(l.mandiName(selected.mandi)),
                    child: PriceChart(points: selected.points),
                  ),
                  SectionCard(
                    title: l.latestPrices,
                    child: Column(
                      children: [
                        for (final p in data.latest)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            selected: p.mandi == selected.mandi,
                            title: Text(l.mandiName(p.mandi)),
                            subtitle: Text(
                              '${l.district(p.district)} · '
                              '${p.date.toIso8601String().substring(0, 10)}',
                            ),
                            trailing: Text(formatMoney(p.pricePkrPer40kg), style: context.text.titleMedium),
                            onTap: () => setState(() => _mandi = p.mandi),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

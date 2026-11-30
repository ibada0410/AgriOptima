/// Sell / route: best mandis by net revenue, map with the road and Pareto choices.
library;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/units.dart';
import '../../data/repository.dart';
import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/map.dart';

/// Mirrors WEIGHT_PRESETS in the Python config.
const Map<String, RouteWeights> weightPresets = {
  'balanced': RouteWeights(alpha: 1, beta: 30, gamma: 0.5, delta: 10),
  'fastest': RouteWeights(alpha: 0, beta: 1, gamma: 0, delta: 0),
  'cheapest': RouteWeights(alpha: 1, beta: 0, gamma: 0.3, delta: 0),
  'gentlest': RouteWeights(alpha: 0.05, beta: 0, gamma: 1, delta: 0),
  'freshest': RouteWeights(alpha: 0, beta: 0.001, gamma: 0, delta: 1),
};

const List<String> sellableCrops = ['wheat', 'rice', 'cotton', 'maize', 'sugarcane', 'potato', 'tomato', 'mango'];

List<LatLng> routePoints(RouteInfo route) => [for (final c in route.geometry.coordinates) LatLng(c[1], c[0])];

class SellScreen extends StatelessWidget {
  const SellScreen({super.key});

  @override
  Widget build(BuildContext context) => AgriScaffold(
    title: context.l10n.sellTitle,
    showSettings: true,
    body: WithFarm(
      builder: (farm) => _SellBody(key: ValueKey(farm.id), farm: farm),
    ),
  );
}

class _SellBody extends ConsumerStatefulWidget {
  const _SellBody({super.key, required this.farm});

  final Farm farm;

  @override
  ConsumerState<_SellBody> createState() => _SellBodyState();
}

class _SellBodyState extends ConsumerState<_SellBody> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController(text: '50');
  String _crop = 'tomato';
  String? _preset = 'balanced';
  RouteWeights _weights = weightPresets['balanced']!;
  Cached<Recommendation>? _result;
  Cached<RouteResult>? _options;
  int _selected = 0;
  int _option = 0;
  bool _busy = false;
  bool _comparing = false;
  Object? _error;
  int _request = 0; // ignores answers to older searches

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final request = ++_request;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(repositoryProvider)
          .recommend(
            lat: widget.farm.lat,
            lon: widget.farm.lon,
            crop: _crop,
            quantityKg: parseNumber(_quantity.text)! * kgPerMaund,
            weights: _weights,
          );
      if (!mounted || request != _request) return;
      setState(() {
        _result = result;
        _selected = 0;
        _options = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = e;
        _result = null;
      });
    } finally {
      if (mounted && request == _request) setState(() => _busy = false);
    }
  }

  Future<void> _compare(MandiOption option) async {
    final request = _request;
    setState(() => _comparing = true);
    try {
      final routes = await ref
          .read(repositoryProvider)
          .routeOptions(
            lat: widget.farm.lat,
            lon: widget.farm.lon,
            mandi: option.mandi,
            crop: _crop,
            quantityKg: _result!.data.quantityKg,
          );
      if (!mounted || request != _request) return;
      setState(() {
        _options = routes;
        _option = 0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context.l10n, e))));
    } finally {
      if (mounted) setState(() => _comparing = false);
    }
  }

  void _usePreset(String name) {
    setState(() {
      _preset = name;
      _weights = weightPresets[name]!;
    });
    if (_result != null) _search();
  }

  Widget _slider(String key, String label, double value, double max, RouteWeights Function(double) apply) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(max <= 5 ? 1 : 0)}'),
        Slider(
          key: Key('weight-$key'),
          value: value.clamp(0, max),
          max: max,
          divisions: 50,
          onChanged: (v) {
            final next = apply(v);
            // at least one weight must stay positive
            if (next.alpha + next.beta + next.gamma + next.delta <= 0) return;
            setState(() {
              _weights = next;
              _preset = null;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final result = _result;
    return Form(
      key: _form,
      child: PageList(
        children: [
          FarmPicker(farm: widget.farm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const Key('sell-open-mandi'),
              onPressed: () => context.push('/mandi'),
              icon: const Icon(Icons.gavel),
              label: Text(l.mandiTitle),
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: const Key('sell-crop'),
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
              _result = null;
              _options = null;
            }),
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('sell-quantity'),
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.quantityMaunds,
              helperText: l.maundNote,
              prefixIcon: const Icon(Icons.scale_outlined),
            ),
            validator: (v) {
              final value = parseNumber(v ?? '');
              if (value == null) return l.invalidNumber;
              return value > 0 && value <= 25000 ? null : l.mustBePositive;
            },
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in {
                'balanced': (l.preset_balanced, Icons.balance),
                'fastest': (l.preset_fastest, Icons.bolt),
                'cheapest': (l.preset_cheapest, Icons.savings_outlined),
                'gentlest': (l.preset_gentlest, Icons.airline_seat_recline_normal),
                'freshest': (l.preset_freshest, Icons.ac_unit),
              }.entries)
                ChoiceChip(
                  key: Key('preset-${entry.key}'),
                  avatar: Icon(entry.value.$2, size: 18),
                  label: Text(entry.value.$1),
                  selected: _preset == entry.key,
                  showCheckmark: false,
                  onSelected: (_) => _usePreset(entry.key),
                ),
            ],
          ),
          ExpansionTile(
            key: const Key('advanced'),
            title: Text(l.advanced),
            tilePadding: EdgeInsets.zero,
            children: [
              _slider('alpha', l.weightDistance, _weights.alpha, 5, (v) => _weights.copyWith(alpha: v)),
              _slider('beta', l.weightTime, _weights.beta, 100, (v) => _weights.copyWith(beta: v)),
              _slider('gamma', l.weightRough, _weights.gamma, 5, (v) => _weights.copyWith(gamma: v)),
              _slider('delta', l.weightSpoil, _weights.delta, 50, (v) => _weights.copyWith(delta: v)),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('find-markets'),
            onPressed: _busy ? null : _search,
            icon: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
                : const Icon(Icons.search),
            label: Text(l.findMarkets),
          ),
          if (_error != null) ErrorState(error: _error!, onRetry: _search, compact: true),
          if (result != null) ..._results(context, result),
        ],
      ),
    );
  }

  List<Widget> _results(BuildContext context, Cached<Recommendation> result) {
    final l = context.l10n;
    final options = result.data.recommendations;
    if (options.isEmpty) return [Text(l.noData)];
    final chosen = options[_selected.clamp(0, options.length - 1)];
    final alternatives = _options?.data.routes;
    final route = alternatives == null ? chosen.route : alternatives[_option.clamp(0, alternatives.length - 1)];
    final minutes = (route.durationH * 60).round();
    final eta = DateTime.tryParse(route.eta);
    final points = routePoints(route);
    final farm = LatLng(widget.farm.lat, widget.farm.lon);

    Widget stat(IconData icon, String label, String value) => SizedBox(
      width: 140,
      child: Row(
        children: [
          Icon(icon, color: context.colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.labelSmall),
                Text(value, style: context.text.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );

    return [
      const SizedBox(height: 12),
      LastUpdated(result),
      Text(l.topMarkets, style: context.text.titleLarge),
      for (final (i, option) in options.indexed)
        Card(
          color: i == _selected ? context.colors.primaryContainer : null,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('mandi-$i'),
            onTap: () => setState(() {
              _selected = i;
              _options = null;
            }),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}. ${l.mandiName(option.mandi)}', style: context.text.titleMedium),
                  Text(
                    '${l.district(option.district)} · '
                    '${l.pricePerMaund(formatMoney(option.pricePkrPer40kg))} · ${l.priceAsOf(option.priceDate)}',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${l.netIncome}: ${formatMoney(option.netRevenuePkr)}',
                    style: context.text.titleLarge?.copyWith(color: context.colors.primary),
                  ),
                  Text(
                    '${l.saleValue} ${formatMoney(option.grossValuePkr)} − '
                    '${l.transportCost} ${formatMoney(option.transportCostPkr)} − '
                    '${l.spoilage} ${formatMoney(option.spoilageLossPkr)}',
                  ),
                ],
              ),
            ),
          ),
        ),
      const SizedBox(height: 8),
      SizedBox(
        height: mapHeight(context, 340),
        child: AgriMap(
          key: ValueKey('route-map-$_selected-$_option-${points.length}'),
          center: farm,
          fit: points,
          layers: [
            PolylineLayer(
              polylines: [
                if (alternatives != null)
                  for (final other in alternatives)
                    if (other != route)
                      Polyline(
                        points: routePoints(other),
                        strokeWidth: 3,
                        color: Colors.blueGrey.withValues(alpha: 0.7),
                      ),
                Polyline(points: points, strokeWidth: 5, color: const Color(0xFF1565C0)),
              ],
            ),
            MarkerLayer(
              markers: [
                pinMarker(farm, icon: Icons.home, color: const Color(0xFF2E7D32)),
                pinMarker(LatLng(chosen.lat, chosen.lon), icon: Icons.storefront, color: const Color(0xFFD84315)),
              ],
            ),
          ],
        ),
      ),
      SectionCard(
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            stat(Icons.straighten, l.distance, l.km(route.distanceKm.toStringAsFixed(1))),
            stat(Icons.schedule, l.travelTime, l.hoursMinutes(minutes ~/ 60, minutes % 60)),
            if (eta != null) stat(Icons.flag_outlined, l.arrival, DateFormat('HH:mm', 'en').format(eta)),
            stat(Icons.compost, l.valueLost, '${route.valueLostPct.toStringAsFixed(2)}%'),
            stat(Icons.local_shipping_outlined, l.transportCost, formatMoney(route.transportCostPkr)),
          ],
        ),
      ),
      if (alternatives == null)
        OutlinedButton.icon(
          key: const Key('compare-routes'),
          onPressed: _comparing ? null : () => _compare(chosen),
          icon: _comparing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
              : const Icon(Icons.alt_route),
          label: Text(l.showOptions),
        )
      else
        SectionCard(
          title: l.routeOptions,
          icon: Icons.alt_route,
          child: Column(
            children: [
              for (final (i, other) in alternatives.indexed)
                ListTile(
                  selected: i == _option,
                  leading: Icon(i == _option ? Icons.radio_button_checked : Icons.radio_button_off),
                  title: Text(other.bestFor.isEmpty ? l.otherRoute : other.bestFor.map(l.routeTag).join(' · ')),
                  subtitle: Text(
                    '${l.km(other.distanceKm.toStringAsFixed(0))} · '
                    '${l.hoursMinutes((other.durationH * 60).round() ~/ 60, (other.durationH * 60).round() % 60)} · '
                    '${l.valueLost} ${other.valueLostPct.toStringAsFixed(2)}%',
                  ),
                  onTap: () => setState(() => _option = i),
                ),
            ],
          ),
        ),
      Text(l.mandiLocationNote, style: context.text.bodySmall),
    ];
  }
}

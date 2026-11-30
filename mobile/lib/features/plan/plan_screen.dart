/// Planting plan (MILP): inputs, allocation donut, profit band and binding limits.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/units.dart';
import '../../data/repository.dart';
import '../../l10n/labels.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) => AgriScaffold(
    title: context.l10n.planTitle,
    showSettings: true,
    body: WithFarm(
      builder: (farm) => _PlanForm(key: ValueKey(farm.id), farm: farm),
    ),
  );
}

class _PlanForm extends ConsumerStatefulWidget {
  const _PlanForm({super.key, required this.farm});

  final Farm farm;

  @override
  ConsumerState<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends ConsumerState<_PlanForm> {
  final _form = GlobalKey<FormState>();
  final _area = TextEditingController();
  final _budget = TextEditingController();
  final _water = TextEditingController();
  late String _season = seasonFor(ref.read(clockProvider)());
  late AreaUnit _unit = ref.read(settingsProvider).areaUnit;
  double _risk = 0.3;
  double _share = 0.6;
  bool _vegetables = false;
  bool _busy = false;
  Cached<AllocationPlan>? _result;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final acres = widget.farm.acreage;
    _area.text = formatNumber(areaFromAcres(acres, _unit)).replaceAll(',', '');
    // starting guesses the farmer can change
    _budget.text = (acres * 80000).round().toString();
    _water.text = (acres * 35).round().toString();
  }

  @override
  void dispose() {
    _area.dispose();
    _budget.dispose();
    _water.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(repositoryProvider)
          .optimise(
            AllocationInput(
              lat: widget.farm.lat,
              lon: widget.farm.lon,
              season: _season,
              totalAcres: areaToAcres(parseNumber(_area.text)!, _unit),
              capitalPkr: parseNumber(_budget.text)!,
              waterM3: parseNumber(_water.text)! * m3PerAcreInch,
              riskAversion: double.parse(_risk.toStringAsFixed(2)),
              maxCropShare: double.parse(_share.toStringAsFixed(2)),
              includeVegetables: _vegetables,
            ),
          );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _result = null;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _number(
    Key key,
    TextEditingController controller,
    String label,
    IconData icon, {
    bool allowZero = true,
    String? helper,
  }) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: TextFormField(
        key: key,
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), helperText: helper, helperMaxLines: 2),
        validator: (v) {
          final value = parseNumber(v ?? '');
          if (value == null) return l.invalidNumber;
          if (value < 0 || (!allowZero && value == 0)) return l.mustBePositive;
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // keep the same land when the display unit changes
    ref.listen(settingsProvider.select((s) => s.areaUnit), (_, next) {
      final value = parseNumber(_area.text);
      if (value != null) _area.text = formatNumber(areaFromAcres(areaToAcres(value, _unit), next));
      _unit = next;
    });
    final unit = ref.watch(settingsProvider.select((s) => s.areaUnit));
    final unitName = unit == AreaUnit.acre ? l.acre : l.hectare;
    return Form(
      key: _form,
      child: PageList(
        children: [
          FarmPicker(farm: widget.farm),
          const SizedBox(height: 4),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'rabi', label: Text(l.season_rabi)),
              ButtonSegment(value: 'kharif', label: Text(l.season_kharif)),
            ],
            selected: {_season},
            onSelectionChanged: (s) => setState(() => _season = s.first),
          ),
          _number(const Key('plan-area'), _area, l.landToPlant(unitName), Icons.crop_square, allowZero: false),
          _number(const Key('plan-budget'), _budget, l.budget, Icons.payments_outlined),
          _number(const Key('plan-water'), _water, l.waterAvailable, Icons.water_drop_outlined, helper: l.waterHelp),
          const SizedBox(height: 8),
          Text(l.riskTitle, style: context.text.titleMedium),
          Slider(
            key: const Key('plan-risk'),
            value: _risk,
            divisions: 10,
            label: '${(_risk * 100).round()}%',
            onChanged: (v) => setState(() => _risk = v),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(l.riskLow)),
              Expanded(child: Text(l.riskHigh, textAlign: TextAlign.end)),
            ],
          ),
          ExpansionTile(
            title: Text(l.moreOptions),
            tilePadding: EdgeInsets.zero,
            children: [
              Text(l.maxShare('${(_share * 100).round()}')),
              Slider(value: _share, min: 0.2, max: 1, divisions: 8, onChanged: (v) => setState(() => _share = v)),
              SwitchListTile(
                title: Text(l.includeVegetables),
                subtitle: Text(l.includeVegetablesHelp),
                value: _vegetables,
                onChanged: (v) => setState(() => _vegetables = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('make-plan'),
            onPressed: _busy ? null : _submit,
            icon: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
                : const Icon(Icons.auto_awesome),
            label: Text(l.makePlan),
          ),
          if (_error != null) ErrorState(error: _error!, onRetry: _submit, compact: true),
          if (_result != null) PlanResult(result: _result!, farm: widget.farm),
        ],
      ),
    );
  }
}

class PlanResult extends ConsumerWidget {
  const PlanResult({super.key, required this.result, required this.farm});

  final Cached<AllocationPlan> result;
  final Farm farm;

  String _limitText(BuildContext context, PlanConstraint c) {
    final l = context.l10n;
    final crop = l.cropName(c.crop ?? '');
    return switch (c.kind) {
      'land' => l.limit_land,
      'capital' => l.limit_capital,
      'water' => l.limit_water,
      'diversity' => l.limit_diversity(crop),
      'crop_max' => l.limit_crop_max(crop),
      _ => l.limit_crop_min(crop),
    };
  }

  String? _shadowText(BuildContext context, PlanConstraint c) {
    final price = c.shadowPrice;
    if (price == null || price <= 0) return null;
    final l = context.l10n;
    return switch (c.kind) {
      'land' => l.shadow_land(formatMoney(price)),
      'capital' => l.shadow_capital(formatMoney(price * 1000)),
      'water' => l.shadow_water(formatMoney(price * m3PerAcreInch)),
      _ => null,
    };
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final plan = result.data;
    try {
      await ref
          .read(repositoryProvider)
          .savePlan('${l.seasonName(plan.season)} · ${farm.name}', farm.id, plan.toJson());
      messenger.showSnackBar(SnackBar(content: Text(l.planSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(l, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plan = result.data;
    final unit = ref.watch(settingsProvider.select((s) => s.areaUnit));
    final unitName = unit == AreaUnit.acre ? l.acre : l.hectare;
    String area(double acres) => '${formatNumber(areaFromAcres(acres, unit))} $unitName';
    final totals = plan.totals;
    if (plan.status != 'optimal' || totals == null) {
      return Card(
        color: context.colors.errorContainer,
        child: ListTile(leading: const Icon(Icons.block), title: Text(l.infeasible), subtitle: Text(plan.message)),
      );
    }
    final planted = plan.allocation.where((r) => r.acres > 0).toList();
    final binding = plan.constraints.where((c) => c.binding).toList();

    Widget profit(String label, double value, [TextStyle? style]) => Expanded(
      child: Column(
        children: [
          Text(label, style: context.text.labelMedium, textAlign: TextAlign.center),
          FittedBox(
            child: Text(formatMoneyShort(value), textDirection: TextDirection.ltr, style: style),
          ),
        ],
      ),
    );

    String used(PlanConstraint c) => switch (c.kind) {
      'capital' => l.usedOf(formatMoney(c.used), formatMoney(c.limit)),
      'water' => l.usedOf(
        formatNumber(c.used / m3PerAcreInch),
        '${formatNumber(c.limit / m3PerAcreInch)} ${l.acreInches}',
      ),
      _ => l.usedOf(area(c.used), area(c.limit)),
    };

    return Column(
      key: const Key('plan-result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        LastUpdated(result),
        SectionCard(
          title: l.yourPlan,
          icon: Icons.pie_chart_outline,
          child: planted.isEmpty
              ? Text(l.nothingToPlant)
              : Column(
                  children: [
                    Donut(
                      center: area(totals.acresUsed),
                      slices: [
                        for (final r in planted) DonutSlice(r.crop, r.acres, cropColors[r.crop] ?? leafGreen),
                        if (totals.acresIdle > 1e-6)
                          DonutSlice('idle', totals.acresIdle, context.colors.surfaceContainerHighest),
                      ],
                    ),
                    for (final r in planted)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(radius: 9, backgroundColor: cropColors[r.crop] ?? leafGreen),
                        title: Text('${l.cropName(r.crop)}: ${area(r.acres)}', style: context.text.titleMedium),
                        subtitle: Text('${l.expectedProfit}: ${formatMoney(r.expectedProfit)}'),
                      ),
                    if (totals.acresIdle > 1e-6) Text(l.idleLand(area(totals.acresIdle))),
                  ],
                ),
        ),
        SectionCard(
          title: '${l.expectedProfit}: ${formatMoney(totals.expectedProfitPkr)}',
          icon: Icons.trending_up,
          child: Row(
            children: [
              profit(l.profitBadYear, totals.profitLowPkr, context.text.titleMedium),
              profit(
                l.profitNormalYear,
                totals.profitMedianPkr,
                context.text.titleLarge?.copyWith(color: context.colors.primary),
              ),
              profit(l.profitGoodYear, totals.profitHighPkr, context.text.titleMedium),
            ],
          ),
        ),
        SectionCard(
          title: l.whatLimits,
          icon: Icons.front_hand_outlined,
          child: binding.isEmpty
              ? Text(l.nothingLimits)
              : Column(
                  children: [
                    for (final c in binding)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.priority_high),
                        title: Text(_limitText(context, c)),
                        subtitle: Text([used(c), ?_shadowText(context, c)].join('\n')),
                      ),
                  ],
                ),
        ),
        ExpansionTile(
          title: Text(l.assumptions),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in [...plan.assumptions, ...plan.notes])
                  Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 6), child: Text('• $line')),
              ],
            ),
          ],
        ),
        OutlinedButton.icon(
          key: const Key('save-plan'),
          onPressed: () => _save(context, ref),
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(l.savePlan),
        ),
      ],
    );
  }
}

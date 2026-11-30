/// Digital mandi: offer a lot, bid, and follow a deal through the practice escrow.
/// Nothing here is cached: a bid or a deal step must always show the server's answer.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/units.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../models/auction.dart';
import '../../state/providers.dart';
import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';

const listingCrops = ['wheat', 'rice', 'cotton', 'maize', 'sugarcane', 'potato', 'tomato', 'mango'];
const _districts = [
  'Lahore', 'Faisalabad', 'Multan', 'Rawalpindi', 'Sargodha', 'Gujranwala', 'Bahawalpur', 'Sahiwal',
  'Rahim Yar Khan', 'Dera Ghazi Khan', 'Jhang', 'Okara', 'Sialkot', 'Bahawalnagar', //
];

String _when(DateTime time) => DateFormat('d MMM, HH:mm', 'en').format(time);
String _maunds(double kg) => formatNumber(kg / kgPerMaund);

/// Asks before a step that cannot be undone.
Future<bool> _confirm(BuildContext context, String question) async {
  final l = context.l10n;
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.cancel)),
        FilledButton(key: const Key('confirm-yes'), onPressed: () => Navigator.pop(dialog, true), child: Text(l.ok)),
      ],
    ),
  );
  return answer ?? false;
}

class MandiScreen extends ConsumerWidget {
  const MandiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tabs = [l.mandiOpen, l.mandiSelling, l.mandiBidding, l.mandiDeals];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: nightField,
        appBar: AppBar(
          title: Text(l.mandiTitle),
          flexibleSpace: const FieldBackground(),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final (i, name) in tabs.indexed) Tab(key: Key('mandi-tab-$i'), text: name)],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('new-listing'),
          onPressed: () => context.push('/mandi/new'),
          icon: const Icon(Icons.add),
          label: Text(l.mandiSellLot),
        ),
        body: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
          child: Material(
            color: context.colors.surface,
            child: const Column(
              children: [
                _PracticeNotice(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _Listings(scope: 'open'),
                      _Listings(scope: 'selling'),
                      _Listings(scope: 'bidding'),
                      _Deals(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PracticeNotice extends StatelessWidget {
  const _PracticeNotice();

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.tertiaryContainer,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: context.colors.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.mandiPractice,
              key: const Key('practice-notice'),
              style: TextStyle(color: context.colors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Listings extends ConsumerWidget {
  const _Listings({required this.scope});

  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final value = ref.watch(listingsProvider(scope));
    return value.when(
      loading: () => const Loading(),
      error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(listingsProvider(scope))),
      data: (rows) => RefreshIndicator(
        onRefresh: () => ref.refresh(listingsProvider(scope).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l.mandiEmpty, textAlign: TextAlign.center),
              ),
            for (final row in rows)
              Card(
                child: ListTile(
                  key: Key('listing-${row.id}'),
                  title: Text('${l.cropName(row.crop)} · ${l.mandiMaunds(_maunds(row.quantityKg))}'),
                  subtitle: Text(
                    '${l.district(row.district)} · ${l.listingStatus(row.status)}\n'
                    '${row.bestBid == null ? l.mandiReserve(formatMoney(row.reserve)) : l.mandiBestBid(formatMoney(row.bestBid!))}'
                    ' · ${l.mandiEnds(_when(row.endsAt))}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/mandi/listing/${row.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Deals extends ConsumerWidget {
  const _Deals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ref
        .watch(dealsProvider)
        .when(
          loading: () => const Loading(),
          error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(dealsProvider)),
          data: (deals) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (deals.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(l.mandiNoDeals, textAlign: TextAlign.center),
                ),
              for (final deal in deals) _DealCard(deal: deal),
            ],
          ),
        );
  }
}

class _DealCard extends ConsumerStatefulWidget {
  const _DealCard({required this.deal});

  final EscrowDeal deal;

  @override
  ConsumerState<_DealCard> createState() => _DealCardState();
}

class _DealCardState extends ConsumerState<_DealCard> {
  bool _busy = false;

  Future<void> _act(String action) async {
    final l = context.l10n;
    final label = l.escrowAction(action);
    if (!await _confirm(context, l.mandiConfirmStep(label))) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).dealAction(widget.deal.id, action);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context.l10n, e))));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(dealsProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final deal = widget.deal;
    return SectionCard(
      key: Key('deal-${deal.id}'),
      title: '${l.cropName(deal.crop)} · ${l.mandiMaunds(_maunds(deal.quantityKg))}',
      icon: Icons.handshake_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatMoney(deal.amount), textDirection: TextDirection.ltr, style: context.text.headlineSmall),
          Text(deal.role == 'buyer' ? l.mandiYouBuy(deal.counterparty) : l.mandiYouSell(deal.counterparty)),
          const SizedBox(height: 6),
          Chip(label: Text(l.escrowStatus(deal.status))),
          Text(deal.notice, style: context.text.bodySmall),
          if (deal.actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final action in deal.actions)
                    FilledButton.tonal(
                      key: Key('deal-${deal.id}-$action'),
                      onPressed: _busy ? null : () => _act(action),
                      child: Text(l.escrowAction(action)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ListingScreen extends ConsumerStatefulWidget {
  const ListingScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends ConsumerState<ListingScreen> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() step) async {
    setState(() => _busy = true);
    try {
      await step();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context.l10n, e))));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref
          ..invalidate(listingProvider(widget.id))
          ..invalidate(listingsProvider)
          ..invalidate(dealsProvider);
      }
    }
  }

  Future<void> _bid(AuctionListing row) async {
    if (!_form.currentState!.validate()) return;
    final price = parseNumber(_price.text)!;
    final l = context.l10n;
    if (!await _confirm(context, l.mandiConfirmBid(formatMoney(price)))) return;
    await _run(() async {
      await ref.read(repositoryProvider).placeBid(row.id, price);
      _price.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AgriScaffold(
      title: l.mandiListing,
      body: ref
          .watch(listingProvider(widget.id))
          .when(
            loading: () => const Loading(),
            error: (e, _) => ErrorState(error: e, onRetry: () => ref.invalidate(listingProvider(widget.id))),
            data: (row) => _body(context, l, row),
          ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, AuctionListing row) {
    final open = row.status == 'open';
    return PageList(
      children: [
        const _PracticeNotice(),
        SectionCard(
          title: '${l.cropName(row.crop)} · ${l.mandiMaunds(_maunds(row.quantityKg))}',
          icon: Icons.inventory_2_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l.district(row.district)} · ${row.seller}'),
              Text(l.mandiReserve(formatMoney(row.reserve))),
              Text(
                row.bestBid == null ? l.mandiNoBids : l.mandiBestBid(formatMoney(row.bestBid!)),
                style: context.text.titleLarge?.copyWith(color: context.colors.primary),
              ),
              Text('${l.listingStatus(row.status)} · ${l.mandiEnds(_when(row.endsAt))}'),
              if (row.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(row.note)),
            ],
          ),
        ),
        if (open && !row.mine)
          SectionCard(
            title: l.mandiYourBid,
            icon: Icons.gavel,
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('bid-price'),
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l.mandiPriceField,
                      helperText: l.mandiMinimum(formatMoney(row.minimumNextBid)),
                      helperMaxLines: 2,
                    ),
                    validator: (text) {
                      final value = parseNumber(text ?? '');
                      if (value == null) return l.invalidNumber;
                      return value < row.minimumNextBid ? l.mandiMinimum(formatMoney(row.minimumNextBid)) : null;
                    },
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const Key('place-bid'),
                    onPressed: _busy ? null : () => _bid(row),
                    child: Text(l.mandiPlaceBid),
                  ),
                ],
              ),
            ),
          ),
        if (open && row.mine)
          row.bidCount > 0
              ? FilledButton.icon(
                  key: const Key('accept-bid'),
                  icon: const Icon(Icons.check),
                  label: Text(l.mandiAccept),
                  onPressed: _busy
                      ? null
                      : () async {
                          if (await _confirm(context, l.mandiConfirmAccept(formatMoney(row.bestBid!)))) {
                            await _run(() => ref.read(repositoryProvider).acceptBid(row.id));
                          }
                        },
                )
              : OutlinedButton.icon(
                  key: const Key('cancel-listing'),
                  icon: const Icon(Icons.close),
                  label: Text(l.mandiWithdraw),
                  onPressed: _busy
                      ? null
                      : () async {
                          if (await _confirm(context, l.mandiConfirmStep(l.mandiWithdraw))) {
                            await _run(() => ref.read(repositoryProvider).cancelListing(row.id));
                          }
                        },
                ),
        if (row.escrowId != null) Padding(padding: const EdgeInsets.all(8), child: Text(l.mandiSeeDeals)),
        if (row.bids.isNotEmpty)
          SectionCard(
            title: l.mandiBids('${row.bidCount}'),
            child: Column(
              children: [
                for (final bid in row.bids)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(formatMoney(bid.price), textDirection: TextDirection.ltr),
                    subtitle: Text([if (bid.mine) l.mandiYou else ?bid.bidder, _when(bid.createdAt)].join(' · ')),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class NewListingScreen extends ConsumerStatefulWidget {
  const NewListingScreen({super.key});

  @override
  ConsumerState<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends ConsumerState<NewListingScreen> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _reserve = TextEditingController();
  final _note = TextEditingController();
  String _crop = 'wheat';
  String? _district;
  int _hours = 48;
  bool _busy = false;

  @override
  void dispose() {
    _quantity.dispose();
    _reserve.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(String district) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(repositoryProvider)
          .createListing(
            crop: _crop,
            quantityKg: parseNumber(_quantity.text)! * kgPerMaund,
            reserve: parseNumber(_reserve.text)!,
            district: district,
            note: _note.text.trim(),
            hours: _hours,
          );
      if (!mounted) return;
      ref.invalidate(listingsProvider);
      context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(context.l10n, e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // start from the district of the selected farm
    final farmDistrict = ref.watch(selectedFarmProvider).value?.nearestDistrict;
    final district = _district ?? (_districts.contains(farmDistrict) ? farmDistrict! : _districts.first);
    String? positive(String? text) {
      final value = parseNumber(text ?? '');
      if (value == null) return l.invalidNumber;
      return value > 0 ? null : l.mustBePositive;
    }

    return AgriScaffold(
      title: l.mandiSellLot,
      body: Form(
        key: _form,
        child: PageList(
          children: [
            const _PracticeNotice(),
            DropdownButtonFormField<String>(
              key: const Key('lot-crop'),
              initialValue: _crop,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.crop),
              items: [
                for (final c in listingCrops)
                  DropdownMenuItem(
                    value: c,
                    child: Text(l.cropName(c), overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (c) => setState(() => _crop = c!),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('lot-quantity'),
              controller: _quantity,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.quantityMaunds),
              validator: positive,
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('lot-reserve'),
              controller: _reserve,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.mandiReserveField, helperText: l.maundNote),
              validator: positive,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('lot-district-$district'),
              initialValue: district,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.mandiDistrict),
              items: [for (final d in _districts) DropdownMenuItem(value: d, child: Text(l.district(d)))],
              onChanged: (d) => setState(() => _district = d),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              initialValue: _hours,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.mandiDuration),
              items: [
                for (final d in [1, 2, 3, 7]) DropdownMenuItem(value: d * 24, child: Text(l.mandiDays('$d'))),
              ],
              onChanged: (h) => setState(() => _hours = h!),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _note,
              maxLength: 500,
              decoration: InputDecoration(labelText: l.mandiNote),
            ),
            const SizedBox(height: 6),
            FilledButton(
              key: const Key('publish-lot'),
              onPressed: _busy ? null : () => _save(district),
              child: Text(l.mandiPublish),
            ),
          ],
        ),
      ),
    );
  }
}

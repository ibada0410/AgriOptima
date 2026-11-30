/// Digital mandi: listings, bids and the practice (simulated) escrow.
library;

import 'models.dart' show Json;

double _num(Object? v) => (v as num).toDouble();
DateTime _time(Object? v) => DateTime.parse(v as String).toLocal();
List<T> _list<T>(Object? v, T Function(Json) parse) => [for (final item in v as List) parse(item as Json)];

class AuctionBid {
  AuctionBid.fromJson(Json j)
    : price = _num(j['price_pkr_per_40kg']),
      bidder = j['bidder'] as String?,
      mine = j['mine'] as bool,
      createdAt = _time(j['created_at']);

  final double price;
  final String? bidder;
  final bool mine;
  final DateTime createdAt;
}

class AuctionListing {
  AuctionListing.fromJson(Json j)
    : id = j['id'] as int,
      crop = j['crop'] as String,
      quantityKg = _num(j['quantity_kg']),
      reserve = _num(j['reserve_pkr_per_40kg']),
      district = j['district'] as String,
      note = j['note'] as String,
      status = j['status'] as String,
      seller = j['seller'] as String,
      mine = j['mine'] as bool,
      bestBid = (j['best_bid_pkr_per_40kg'] as num?)?.toDouble(),
      minimumNextBid = _num(j['minimum_next_bid_pkr_per_40kg']),
      bidCount = j['bid_count'] as int,
      bids = _list(j['bids'], AuctionBid.fromJson),
      escrowId = j['escrow_id'] as int?,
      endsAt = _time(j['ends_at']);

  final int id;
  final String crop, district, note, status, seller;
  final double quantityKg, reserve, minimumNextBid;
  final double? bestBid;
  final bool mine;
  final int bidCount;
  final List<AuctionBid> bids;
  final int? escrowId;
  final DateTime endsAt;
}

class EscrowDeal {
  EscrowDeal.fromJson(Json j)
    : id = j['id'] as int,
      listingId = j['listing_id'] as int,
      crop = j['crop'] as String,
      quantityKg = _num(j['quantity_kg']),
      amount = _num(j['amount_pkr']),
      status = j['status'] as String,
      role = j['role'] as String,
      counterparty = j['counterparty'] as String,
      actions = [for (final a in j['actions'] as List) a as String],
      notice = j['notice'] as String;

  final int id, listingId;
  final String crop, status, role, counterparty, notice;
  final double quantityKg, amount;
  final List<String> actions;
}

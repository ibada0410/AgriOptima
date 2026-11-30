// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CropInfo _$CropInfoFromJson(Map<String, dynamic> json) => _CropInfo(
  crop: json['crop'] as String,
  labelEn: json['label_en'] as String,
  labelUr: json['label_ur'] as String,
  season: json['season'] as String?,
  hasYieldModel: json['has_yield_model'] as bool,
  perishable: json['perishable'] as bool,
);

Map<String, dynamic> _$CropInfoToJson(_CropInfo instance) => <String, dynamic>{
  'crop': instance.crop,
  'label_en': instance.labelEn,
  'label_ur': instance.labelUr,
  'season': instance.season,
  'has_yield_model': instance.hasYieldModel,
  'perishable': instance.perishable,
};

_MandiInfo _$MandiInfoFromJson(Map<String, dynamic> json) => _MandiInfo(
  name: json['name'] as String,
  district: json['district'] as String,
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  cropsAccepted: (json['crops_accepted'] as List<dynamic>).map((e) => e as String).toList(),
  coordsApproximate: json['coords_approximate'] as bool,
  isSynthetic: json['is_synthetic'] as bool,
);

Map<String, dynamic> _$MandiInfoToJson(_MandiInfo instance) => <String, dynamic>{
  'name': instance.name,
  'district': instance.district,
  'lat': instance.lat,
  'lon': instance.lon,
  'crops_accepted': instance.cropsAccepted,
  'coords_approximate': instance.coordsApproximate,
  'is_synthetic': instance.isSynthetic,
};

_Health _$HealthFromJson(Map<String, dynamic> json) => _Health(
  status: json['status'] as String,
  apiVersion: json['api_version'] as String,
  missing: (json['missing'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  synthetic:
      (json['synthetic'] as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as bool)) ?? const <String, bool>{},
);

Map<String, dynamic> _$HealthToJson(_Health instance) => <String, dynamic>{
  'status': instance.status,
  'api_version': instance.apiVersion,
  'missing': instance.missing,
  'synthetic': instance.synthetic,
};

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: (json['id'] as num).toInt(),
  username: json['username'] as String,
  displayName: json['display_name'] as String? ?? '',
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'display_name': instance.displayName,
};

_AuthSession _$AuthSessionFromJson(Map<String, dynamic> json) => _AuthSession(
  accessToken: json['access_token'] as String,
  user: User.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuthSessionToJson(_AuthSession instance) => <String, dynamic>{
  'access_token': instance.accessToken,
  'user': instance.user.toJson(),
};

_Farm _$FarmFromJson(Map<String, dynamic> json) => _Farm(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  acreage: (json['acreage'] as num).toDouble(),
  nearestDistrict: json['nearest_district'] as String,
);

Map<String, dynamic> _$FarmToJson(_Farm instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'lat': instance.lat,
  'lon': instance.lon,
  'acreage': instance.acreage,
  'nearest_district': instance.nearestDistrict,
};

_SoilValue _$SoilValueFromJson(Map<String, dynamic> json) => _SoilValue(
  value: (json['value'] as num).toDouble(),
  std: (json['std'] as num).toDouble(),
  unit: json['unit'] as String? ?? '',
  category: json['category'] as String,
  interpretation: json['interpretation'] as String,
);

Map<String, dynamic> _$SoilValueToJson(_SoilValue instance) => <String, dynamic>{
  'value': instance.value,
  'std': instance.std,
  'unit': instance.unit,
  'category': instance.category,
  'interpretation': instance.interpretation,
};

_SoilReport _$SoilReportFromJson(Map<String, dynamic> json) => _SoilReport(
  nearestDistrict: json['nearest_district'] as String,
  values: (json['values'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, SoilValue.fromJson(e as Map<String, dynamic>)),
  ),
  outsideSampledArea: json['outside_sampled_area'] as bool,
  nearestSampleKm: (json['nearest_sample_km'] as num).toDouble(),
  warnings: (json['warnings'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$SoilReportToJson(_SoilReport instance) => <String, dynamic>{
  'nearest_district': instance.nearestDistrict,
  'values': instance.values.map((k, e) => MapEntry(k, e.toJson())),
  'outside_sampled_area': instance.outsideSampledArea,
  'nearest_sample_km': instance.nearestSampleKm,
  'warnings': instance.warnings,
};

_GridCell _$GridCellFromJson(Map<String, dynamic> json) => _GridCell(
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  ph: (json['ph'] as num).toDouble(),
  nitrogenPct: (json['nitrogen_pct'] as num).toDouble(),
  moisturePct: (json['moisture_pct'] as num).toDouble(),
  insideSampledArea: json['inside_sampled_area'] as bool,
  predYieldTHa: (json['pred_yield_t_ha'] as num?)?.toDouble(),
  suitabilityIndex: (json['suitability_index'] as num?)?.toDouble(),
);

Map<String, dynamic> _$GridCellToJson(_GridCell instance) => <String, dynamic>{
  'lat': instance.lat,
  'lon': instance.lon,
  'ph': instance.ph,
  'nitrogen_pct': instance.nitrogenPct,
  'moisture_pct': instance.moisturePct,
  'inside_sampled_area': instance.insideSampledArea,
  'pred_yield_t_ha': instance.predYieldTHa,
  'suitability_index': instance.suitabilityIndex,
};

_SoilGrid _$SoilGridFromJson(Map<String, dynamic> json) => _SoilGrid(
  latStep: (json['lat_step'] as num).toDouble(),
  lonStep: (json['lon_step'] as num).toDouble(),
  cells: (json['cells'] as List<dynamic>).map((e) => GridCell.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$SoilGridToJson(_SoilGrid instance) => <String, dynamic>{
  'lat_step': instance.latStep,
  'lon_step': instance.lonStep,
  'cells': instance.cells.map((e) => e.toJson()).toList(),
};

_Band _$BandFromJson(Map<String, dynamic> json) => _Band(
  low: (json['low'] as num).toDouble(),
  median: (json['median'] as num).toDouble(),
  high: (json['high'] as num).toDouble(),
);

Map<String, dynamic> _$BandToJson(_Band instance) => <String, dynamic>{
  'low': instance.low,
  'median': instance.median,
  'high': instance.high,
};

_CropSuitability _$CropSuitabilityFromJson(Map<String, dynamic> json) => _CropSuitability(
  crop: json['crop'] as String,
  rank: (json['rank'] as num).toInt(),
  suitabilityIndex: (json['suitability_index'] as num).toDouble(),
  rating: json['rating'] as String,
  season: json['season'] as String,
  yieldTHa: Band.fromJson(json['yield_t_ha'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CropSuitabilityToJson(_CropSuitability instance) => <String, dynamic>{
  'crop': instance.crop,
  'rank': instance.rank,
  'suitability_index': instance.suitabilityIndex,
  'rating': instance.rating,
  'season': instance.season,
  'yield_t_ha': instance.yieldTHa.toJson(),
};

_Suitability _$SuitabilityFromJson(Map<String, dynamic> json) => _Suitability(
  district: json['district'] as String,
  forecastYear: (json['forecast_year'] as num).toInt(),
  crops: (json['crops'] as List<dynamic>).map((e) => CropSuitability.fromJson(e as Map<String, dynamic>)).toList(),
  warnings: (json['warnings'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$SuitabilityToJson(_Suitability instance) => <String, dynamic>{
  'district': instance.district,
  'forecast_year': instance.forecastYear,
  'crops': instance.crops.map((e) => e.toJson()).toList(),
  'warnings': instance.warnings,
};

_Driver _$DriverFromJson(Map<String, dynamic> json) => _Driver(
  feature: json['feature'] as String,
  label: json['label'] as String,
  unit: json['unit'] as String? ?? '',
  value: (json['value'] as num).toDouble(),
  contributionTHa: (json['contribution_t_ha'] as num).toDouble(),
  text: json['text'] as String,
);

Map<String, dynamic> _$DriverToJson(_Driver instance) => <String, dynamic>{
  'feature': instance.feature,
  'label': instance.label,
  'unit': instance.unit,
  'value': instance.value,
  'contribution_t_ha': instance.contributionTHa,
  'text': instance.text,
};

_FeatureSource _$FeatureSourceFromJson(Map<String, dynamic> json) =>
    _FeatureSource(climate: json['climate'] as String, soil: json['soil'] as String, lags: json['lags'] as String);

Map<String, dynamic> _$FeatureSourceToJson(_FeatureSource instance) => <String, dynamic>{
  'climate': instance.climate,
  'soil': instance.soil,
  'lags': instance.lags,
};

_YieldForecast _$YieldForecastFromJson(Map<String, dynamic> json) => _YieldForecast(
  crop: json['crop'] as String,
  district: json['district'] as String,
  year: (json['year'] as num).toInt(),
  low: (json['low'] as num).toDouble(),
  median: (json['median'] as num).toDouble(),
  high: (json['high'] as num).toDouble(),
  point: (json['point'] as num).toDouble(),
  pointModel: json['point_model'] as String,
  drivers: (json['drivers'] as List<dynamic>).map((e) => Driver.fromJson(e as Map<String, dynamic>)).toList(),
  featureSource: FeatureSource.fromJson(json['feature_source'] as Map<String, dynamic>),
  warnings: (json['warnings'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$YieldForecastToJson(_YieldForecast instance) => <String, dynamic>{
  'crop': instance.crop,
  'district': instance.district,
  'year': instance.year,
  'low': instance.low,
  'median': instance.median,
  'high': instance.high,
  'point': instance.point,
  'point_model': instance.pointModel,
  'drivers': instance.drivers.map((e) => e.toJson()).toList(),
  'feature_source': instance.featureSource.toJson(),
  'warnings': instance.warnings,
};

_AllocationRow _$AllocationRowFromJson(Map<String, dynamic> json) => _AllocationRow(
  crop: json['crop'] as String,
  acres: (json['acres'] as num).toDouble(),
  share: (json['share'] as num).toDouble(),
  costPkr: (json['cost_pkr'] as num).toDouble(),
  waterM3: (json['water_m3'] as num).toDouble(),
  expectedProfit: (json['expected_profit'] as num).toDouble(),
  yieldSource: json['yield_source'] as String,
);

Map<String, dynamic> _$AllocationRowToJson(_AllocationRow instance) => <String, dynamic>{
  'crop': instance.crop,
  'acres': instance.acres,
  'share': instance.share,
  'cost_pkr': instance.costPkr,
  'water_m3': instance.waterM3,
  'expected_profit': instance.expectedProfit,
  'yield_source': instance.yieldSource,
};

_AllocationTotals _$AllocationTotalsFromJson(Map<String, dynamic> json) => _AllocationTotals(
  acresUsed: (json['acres_used'] as num).toDouble(),
  acresIdle: (json['acres_idle'] as num).toDouble(),
  capitalUsedPkr: (json['capital_used_pkr'] as num).toDouble(),
  waterUsedM3: (json['water_used_m3'] as num).toDouble(),
  expectedProfitPkr: (json['expected_profit_pkr'] as num).toDouble(),
  profitLowPkr: (json['profit_low_pkr'] as num).toDouble(),
  profitMedianPkr: (json['profit_median_pkr'] as num).toDouble(),
  profitHighPkr: (json['profit_high_pkr'] as num).toDouble(),
);

Map<String, dynamic> _$AllocationTotalsToJson(_AllocationTotals instance) => <String, dynamic>{
  'acres_used': instance.acresUsed,
  'acres_idle': instance.acresIdle,
  'capital_used_pkr': instance.capitalUsedPkr,
  'water_used_m3': instance.waterUsedM3,
  'expected_profit_pkr': instance.expectedProfitPkr,
  'profit_low_pkr': instance.profitLowPkr,
  'profit_median_pkr': instance.profitMedianPkr,
  'profit_high_pkr': instance.profitHighPkr,
};

_PlanConstraint _$PlanConstraintFromJson(Map<String, dynamic> json) => _PlanConstraint(
  name: json['name'] as String,
  kind: json['kind'] as String,
  crop: json['crop'] as String?,
  limit: (json['limit'] as num).toDouble(),
  used: (json['used'] as num).toDouble(),
  binding: json['binding'] as bool,
  shadowPrice: (json['shadow_price'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PlanConstraintToJson(_PlanConstraint instance) => <String, dynamic>{
  'name': instance.name,
  'kind': instance.kind,
  'crop': instance.crop,
  'limit': instance.limit,
  'used': instance.used,
  'binding': instance.binding,
  'shadow_price': instance.shadowPrice,
};

_AllocationPlan _$AllocationPlanFromJson(Map<String, dynamic> json) => _AllocationPlan(
  status: json['status'] as String,
  message: json['message'] as String? ?? '',
  season: json['season'] as String,
  district: json['district'] as String,
  allocation: (json['allocation'] as List<dynamic>)
      .map((e) => AllocationRow.fromJson(e as Map<String, dynamic>))
      .toList(),
  totals: json['totals'] == null ? null : AllocationTotals.fromJson(json['totals'] as Map<String, dynamic>),
  constraints: (json['constraints'] as List<dynamic>)
      .map((e) => PlanConstraint.fromJson(e as Map<String, dynamic>))
      .toList(),
  notes: (json['notes'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  assumptions: (json['assumptions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$AllocationPlanToJson(_AllocationPlan instance) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'season': instance.season,
  'district': instance.district,
  'allocation': instance.allocation.map((e) => e.toJson()).toList(),
  'totals': instance.totals?.toJson(),
  'constraints': instance.constraints.map((e) => e.toJson()).toList(),
  'notes': instance.notes,
  'assumptions': instance.assumptions,
};

_RouteGeometry _$RouteGeometryFromJson(Map<String, dynamic> json) => _RouteGeometry(
  coordinates: (json['coordinates'] as List<dynamic>)
      .map((e) => (e as List<dynamic>).map((e) => (e as num).toDouble()).toList())
      .toList(),
);

Map<String, dynamic> _$RouteGeometryToJson(_RouteGeometry instance) => <String, dynamic>{
  'coordinates': instance.coordinates,
};

_RouteInfo _$RouteInfoFromJson(Map<String, dynamic> json) => _RouteInfo(
  geometry: RouteGeometry.fromJson(json['geometry'] as Map<String, dynamic>),
  distanceKm: (json['distance_km'] as num).toDouble(),
  durationH: (json['duration_h'] as num).toDouble(),
  eta: json['eta'] as String,
  avgRoughness: (json['avg_roughness'] as num).toDouble(),
  valueLostPct: (json['value_lost_pct'] as num).toDouble(),
  transportCostPkr: (json['transport_cost_pkr'] as num).toDouble(),
  bestFor: (json['best_for'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$RouteInfoToJson(_RouteInfo instance) => <String, dynamic>{
  'geometry': instance.geometry.toJson(),
  'distance_km': instance.distanceKm,
  'duration_h': instance.durationH,
  'eta': instance.eta,
  'avg_roughness': instance.avgRoughness,
  'value_lost_pct': instance.valueLostPct,
  'transport_cost_pkr': instance.transportCostPkr,
  'best_for': instance.bestFor,
};

_RouteResult _$RouteResultFromJson(Map<String, dynamic> json) => _RouteResult(
  algorithm: json['algorithm'] as String,
  routes: (json['routes'] as List<dynamic>).map((e) => RouteInfo.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$RouteResultToJson(_RouteResult instance) => <String, dynamic>{
  'algorithm': instance.algorithm,
  'routes': instance.routes.map((e) => e.toJson()).toList(),
};

_MandiOption _$MandiOptionFromJson(Map<String, dynamic> json) => _MandiOption(
  mandi: json['mandi'] as String,
  district: json['district'] as String,
  lat: (json['lat'] as num).toDouble(),
  lon: (json['lon'] as num).toDouble(),
  pricePkrPer40kg: (json['price_pkr_per_40kg'] as num).toDouble(),
  priceDate: json['price_date'] as String,
  grossValuePkr: (json['gross_value_pkr'] as num).toDouble(),
  spoilageLossPkr: (json['spoilage_loss_pkr'] as num).toDouble(),
  transportCostPkr: (json['transport_cost_pkr'] as num).toDouble(),
  netRevenuePkr: (json['net_revenue_pkr'] as num).toDouble(),
  route: RouteInfo.fromJson(json['route'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MandiOptionToJson(_MandiOption instance) => <String, dynamic>{
  'mandi': instance.mandi,
  'district': instance.district,
  'lat': instance.lat,
  'lon': instance.lon,
  'price_pkr_per_40kg': instance.pricePkrPer40kg,
  'price_date': instance.priceDate,
  'gross_value_pkr': instance.grossValuePkr,
  'spoilage_loss_pkr': instance.spoilageLossPkr,
  'transport_cost_pkr': instance.transportCostPkr,
  'net_revenue_pkr': instance.netRevenuePkr,
  'route': instance.route.toJson(),
};

_Recommendation _$RecommendationFromJson(Map<String, dynamic> json) => _Recommendation(
  crop: json['crop'] as String,
  quantityKg: (json['quantity_kg'] as num).toDouble(),
  temperatureC: (json['temperature_c'] as num).toDouble(),
  recommendations: (json['recommendations'] as List<dynamic>)
      .map((e) => MandiOption.fromJson(e as Map<String, dynamic>))
      .toList(),
  assumptions: (json['assumptions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$RecommendationToJson(_Recommendation instance) => <String, dynamic>{
  'crop': instance.crop,
  'quantity_kg': instance.quantityKg,
  'temperature_c': instance.temperatureC,
  'recommendations': instance.recommendations.map((e) => e.toJson()).toList(),
  'assumptions': instance.assumptions,
};

_RouteWeights _$RouteWeightsFromJson(Map<String, dynamic> json) => _RouteWeights(
  alpha: (json['alpha'] as num).toDouble(),
  beta: (json['beta'] as num).toDouble(),
  gamma: (json['gamma'] as num).toDouble(),
  delta: (json['delta'] as num).toDouble(),
);

Map<String, dynamic> _$RouteWeightsToJson(_RouteWeights instance) => <String, dynamic>{
  'alpha': instance.alpha,
  'beta': instance.beta,
  'gamma': instance.gamma,
  'delta': instance.delta,
};

_PricePoint _$PricePointFromJson(Map<String, dynamic> json) => _PricePoint(
  date: DateTime.parse(json['date'] as String),
  pricePkrPer40kg: (json['price_pkr_per_40kg'] as num).toDouble(),
);

Map<String, dynamic> _$PricePointToJson(_PricePoint instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'price_pkr_per_40kg': instance.pricePkrPer40kg,
};

_PriceSeries _$PriceSeriesFromJson(Map<String, dynamic> json) => _PriceSeries(
  mandi: json['mandi'] as String,
  district: json['district'] as String,
  points: (json['points'] as List<dynamic>).map((e) => PricePoint.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$PriceSeriesToJson(_PriceSeries instance) => <String, dynamic>{
  'mandi': instance.mandi,
  'district': instance.district,
  'points': instance.points.map((e) => e.toJson()).toList(),
};

_LatestPrice _$LatestPriceFromJson(Map<String, dynamic> json) => _LatestPrice(
  mandi: json['mandi'] as String,
  district: json['district'] as String,
  date: DateTime.parse(json['date'] as String),
  pricePkrPer40kg: (json['price_pkr_per_40kg'] as num).toDouble(),
);

Map<String, dynamic> _$LatestPriceToJson(_LatestPrice instance) => <String, dynamic>{
  'mandi': instance.mandi,
  'district': instance.district,
  'date': instance.date.toIso8601String(),
  'price_pkr_per_40kg': instance.pricePkrPer40kg,
};

_MarketPrices _$MarketPricesFromJson(Map<String, dynamic> json) => _MarketPrices(
  crop: json['crop'] as String,
  series: (json['series'] as List<dynamic>).map((e) => PriceSeries.fromJson(e as Map<String, dynamic>)).toList(),
  latest: (json['latest'] as List<dynamic>).map((e) => LatestPrice.fromJson(e as Map<String, dynamic>)).toList(),
);

Map<String, dynamic> _$MarketPricesToJson(_MarketPrices instance) => <String, dynamic>{
  'crop': instance.crop,
  'series': instance.series.map((e) => e.toJson()).toList(),
  'latest': instance.latest.map((e) => e.toJson()).toList(),
};

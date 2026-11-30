/// API payloads (mirrors backend/app/schemas). Regenerate with:
///   dart run build_runner build
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

typedef Json = Map<String, dynamic>;

// ---------- lookup ----------

@freezed
abstract class CropInfo with _$CropInfo {
  const factory CropInfo({
    required String crop,
    required String labelEn,
    required String labelUr,
    String? season,
    required bool hasYieldModel,
    required bool perishable,
  }) = _CropInfo;
  factory CropInfo.fromJson(Json json) => _$CropInfoFromJson(json);
}

@freezed
abstract class MandiInfo with _$MandiInfo {
  const factory MandiInfo({
    required String name,
    required String district,
    required double lat,
    required double lon,
    required List<String> cropsAccepted,
    required bool coordsApproximate,
    required bool isSynthetic,
  }) = _MandiInfo;
  factory MandiInfo.fromJson(Json json) => _$MandiInfoFromJson(json);
}

@freezed
abstract class Health with _$Health {
  const factory Health({
    required String status,
    required String apiVersion,
    @Default(<String>[]) List<String> missing,
    @Default(<String, bool>{}) Map<String, bool> synthetic,
  }) = _Health;
  factory Health.fromJson(Json json) => _$HealthFromJson(json);
}

// ---------- account and farms ----------

@freezed
abstract class User with _$User {
  const factory User({required int id, required String username, @Default('') String displayName}) = _User;
  factory User.fromJson(Json json) => _$UserFromJson(json);
}

@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({required String accessToken, required User user}) = _AuthSession;
  factory AuthSession.fromJson(Json json) => _$AuthSessionFromJson(json);
}

@freezed
abstract class Farm with _$Farm {
  const factory Farm({
    required int id,
    required String name,
    required double lat,
    required double lon,
    required double acreage,
    required String nearestDistrict,
  }) = _Farm;
  factory Farm.fromJson(Json json) => _$FarmFromJson(json);
}

// ---------- soil ----------

@freezed
abstract class SoilValue with _$SoilValue {
  const factory SoilValue({
    required double value,
    required double std,
    @Default('') String unit,
    required String category,
    required String interpretation,
  }) = _SoilValue;
  factory SoilValue.fromJson(Json json) => _$SoilValueFromJson(json);
}

@freezed
abstract class SoilReport with _$SoilReport {
  const factory SoilReport({
    required String nearestDistrict,
    required Map<String, SoilValue> values,
    required bool outsideSampledArea,
    required double nearestSampleKm,
    @Default(<String>[]) List<String> warnings,
  }) = _SoilReport;
  factory SoilReport.fromJson(Json json) => _$SoilReportFromJson(json);
}

@freezed
abstract class GridCell with _$GridCell {
  const factory GridCell({
    required double lat,
    required double lon,
    required double ph,
    required double nitrogenPct,
    required double moisturePct,
    required bool insideSampledArea,
    double? predYieldTHa,
    double? suitabilityIndex,
  }) = _GridCell;
  factory GridCell.fromJson(Json json) => _$GridCellFromJson(json);
}

@freezed
abstract class SoilGrid with _$SoilGrid {
  const factory SoilGrid({required double latStep, required double lonStep, required List<GridCell> cells}) = _SoilGrid;
  factory SoilGrid.fromJson(Json json) => _$SoilGridFromJson(json);
}

// ---------- yield ----------

@freezed
abstract class Band with _$Band {
  const factory Band({required double low, required double median, required double high}) = _Band;
  factory Band.fromJson(Json json) => _$BandFromJson(json);
}

@freezed
abstract class CropSuitability with _$CropSuitability {
  const factory CropSuitability({
    required String crop,
    required int rank,
    required double suitabilityIndex,
    required String rating,
    required String season,
    @JsonKey(name: 'yield_t_ha') required Band yieldTHa,
  }) = _CropSuitability;
  factory CropSuitability.fromJson(Json json) => _$CropSuitabilityFromJson(json);
}

@freezed
abstract class Suitability with _$Suitability {
  const factory Suitability({
    required String district,
    required int forecastYear,
    required List<CropSuitability> crops,
    @Default(<String>[]) List<String> warnings,
  }) = _Suitability;
  factory Suitability.fromJson(Json json) => _$SuitabilityFromJson(json);
}

@freezed
abstract class Driver with _$Driver {
  const factory Driver({
    required String feature,
    required String label,
    @Default('') String unit,
    required double value,
    @JsonKey(name: 'contribution_t_ha') required double contributionTHa,
    required String text,
  }) = _Driver;
  factory Driver.fromJson(Json json) => _$DriverFromJson(json);
}

@freezed
abstract class FeatureSource with _$FeatureSource {
  const factory FeatureSource({required String climate, required String soil, required String lags}) = _FeatureSource;
  factory FeatureSource.fromJson(Json json) => _$FeatureSourceFromJson(json);
}

@freezed
abstract class YieldForecast with _$YieldForecast {
  const factory YieldForecast({
    required String crop,
    required String district,
    required int year,
    required double low,
    required double median,
    required double high,
    required double point,
    required String pointModel,
    required List<Driver> drivers,
    required FeatureSource featureSource,
    @Default(<String>[]) List<String> warnings,
  }) = _YieldForecast;
  factory YieldForecast.fromJson(Json json) => _$YieldForecastFromJson(json);
}

// ---------- allocation ----------

@freezed
abstract class AllocationRow with _$AllocationRow {
  const factory AllocationRow({
    required String crop,
    required double acres,
    required double share,
    required double costPkr,
    @JsonKey(name: 'water_m3') required double waterM3,
    required double expectedProfit,
    required String yieldSource,
  }) = _AllocationRow;
  factory AllocationRow.fromJson(Json json) => _$AllocationRowFromJson(json);
}

@freezed
abstract class AllocationTotals with _$AllocationTotals {
  const factory AllocationTotals({
    required double acresUsed,
    required double acresIdle,
    required double capitalUsedPkr,
    @JsonKey(name: 'water_used_m3') required double waterUsedM3,
    required double expectedProfitPkr,
    required double profitLowPkr,
    required double profitMedianPkr,
    required double profitHighPkr,
  }) = _AllocationTotals;
  factory AllocationTotals.fromJson(Json json) => _$AllocationTotalsFromJson(json);
}

@freezed
abstract class PlanConstraint with _$PlanConstraint {
  const factory PlanConstraint({
    required String name,
    required String kind,
    String? crop,
    required double limit,
    required double used,
    required bool binding,
    double? shadowPrice,
  }) = _PlanConstraint;
  factory PlanConstraint.fromJson(Json json) => _$PlanConstraintFromJson(json);
}

@freezed
abstract class AllocationPlan with _$AllocationPlan {
  const factory AllocationPlan({
    required String status,
    @Default('') String message,
    required String season,
    required String district,
    required List<AllocationRow> allocation,
    AllocationTotals? totals,
    required List<PlanConstraint> constraints,
    @Default(<String>[]) List<String> notes,
    @Default(<String>[]) List<String> assumptions,
  }) = _AllocationPlan;
  factory AllocationPlan.fromJson(Json json) => _$AllocationPlanFromJson(json);
}

// ---------- logistics ----------

@freezed
abstract class RouteGeometry with _$RouteGeometry {
  const factory RouteGeometry({required List<List<double>> coordinates}) = _RouteGeometry;
  factory RouteGeometry.fromJson(Json json) => _$RouteGeometryFromJson(json);
}

@freezed
abstract class RouteInfo with _$RouteInfo {
  const factory RouteInfo({
    required RouteGeometry geometry,
    required double distanceKm,
    required double durationH,
    required String eta,
    required double avgRoughness,
    required double valueLostPct,
    required double transportCostPkr,
    @Default(<String>[]) List<String> bestFor,
  }) = _RouteInfo;
  factory RouteInfo.fromJson(Json json) => _$RouteInfoFromJson(json);
}

@freezed
abstract class RouteResult with _$RouteResult {
  const factory RouteResult({required String algorithm, required List<RouteInfo> routes}) = _RouteResult;
  factory RouteResult.fromJson(Json json) => _$RouteResultFromJson(json);
}

@freezed
abstract class MandiOption with _$MandiOption {
  const factory MandiOption({
    required String mandi,
    required String district,
    required double lat,
    required double lon,
    @JsonKey(name: 'price_pkr_per_40kg') required double pricePkrPer40kg,
    required String priceDate,
    required double grossValuePkr,
    required double spoilageLossPkr,
    required double transportCostPkr,
    required double netRevenuePkr,
    required RouteInfo route,
  }) = _MandiOption;
  factory MandiOption.fromJson(Json json) => _$MandiOptionFromJson(json);
}

@freezed
abstract class Recommendation with _$Recommendation {
  const factory Recommendation({
    required String crop,
    required double quantityKg,
    required double temperatureC,
    required List<MandiOption> recommendations,
    @Default(<String>[]) List<String> assumptions,
  }) = _Recommendation;
  factory Recommendation.fromJson(Json json) => _$RecommendationFromJson(json);
}

@freezed
abstract class RouteWeights with _$RouteWeights {
  const factory RouteWeights({
    required double alpha,
    required double beta,
    required double gamma,
    required double delta,
  }) = _RouteWeights;
  factory RouteWeights.fromJson(Json json) => _$RouteWeightsFromJson(json);
}

// ---------- market ----------

@freezed
abstract class PricePoint with _$PricePoint {
  const factory PricePoint({
    required DateTime date,
    @JsonKey(name: 'price_pkr_per_40kg') required double pricePkrPer40kg,
  }) = _PricePoint;
  factory PricePoint.fromJson(Json json) => _$PricePointFromJson(json);
}

@freezed
abstract class PriceSeries with _$PriceSeries {
  const factory PriceSeries({required String mandi, required String district, required List<PricePoint> points}) =
      _PriceSeries;
  factory PriceSeries.fromJson(Json json) => _$PriceSeriesFromJson(json);
}

@freezed
abstract class LatestPrice with _$LatestPrice {
  const factory LatestPrice({
    required String mandi,
    required String district,
    required DateTime date,
    @JsonKey(name: 'price_pkr_per_40kg') required double pricePkrPer40kg,
  }) = _LatestPrice;
  factory LatestPrice.fromJson(Json json) => _$LatestPriceFromJson(json);
}

@freezed
abstract class MarketPrices with _$MarketPrices {
  const factory MarketPrices({
    required String crop,
    required List<PriceSeries> series,
    required List<LatestPrice> latest,
  }) = _MarketPrices;
  factory MarketPrices.fromJson(Json json) => _$MarketPricesFromJson(json);
}

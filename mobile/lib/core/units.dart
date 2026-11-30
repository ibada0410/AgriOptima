/// Unit conversions. The API speaks t/ha, acres, kg and m³; farmers in Pakistan
/// usually think in maunds (40 kg) per acre.
library;

import 'package:intl/intl.dart';

const double kgPerMaund = 40;
const double acresPerHectare = 2.4710538;
const double m3PerAcreInch = 102.79015;

enum AreaUnit { acre, hectare }

enum YieldUnit { maundPerAcre, tonnePerHectare }

double tHaToMaundAcre(double tHa) => tHa * 1000 / acresPerHectare / kgPerMaund;

double convertYield(double tHa, YieldUnit unit) => unit == YieldUnit.maundPerAcre ? tHaToMaundAcre(tHa) : tHa;

double areaFromAcres(double acres, AreaUnit unit) => unit == AreaUnit.acre ? acres : acres / acresPerHectare;

double areaToAcres(double value, AreaUnit unit) => unit == AreaUnit.acre ? value : value * acresPerHectare;

final NumberFormat _whole = NumberFormat('#,##0', 'en');

String formatMoney(num value) => 'Rs ${_whole.format(value.round())}';

/// Short form for tight places, using the lakh that farmers use.
String formatMoneyShort(num value) {
  final v = value.abs();
  final sign = value < 0 ? '-' : '';
  if (v >= 100000) return '${sign}Rs ${(v / 100000).toStringAsFixed(v >= 1000000 ? 1 : 2)} lakh';
  return formatMoney(value);
}

/// Decimal places that stay readable for small and large numbers.
String formatNumber(num value) {
  final v = value.abs();
  if (v >= 100) return _whole.format(value.round());
  if (v >= 10) return value.toStringAsFixed(1);
  return value.toStringAsFixed(2);
}

/// Parses user input, accepting commas and Urdu/Arabic digits.
double? parseNumber(String text) {
  const eastern = ['٠١٢٣٤٥٦٧٨٩', '۰۱۲۳۴۵۶۷۸۹'];
  var cleaned = text.trim().replaceAll(',', '').replaceAll('٫', '.');
  for (final digits in eastern) {
    for (var i = 0; i < 10; i++) {
      cleaned = cleaned.replaceAll(digits[i], '$i');
    }
  }
  final value = double.tryParse(cleaned);
  return value != null && value.isFinite ? value : null;
}

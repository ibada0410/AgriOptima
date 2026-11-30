/// Maps API keys (crops, features, categories) to localised text.
library;

import 'app_localizations.dart';

const Map<String, String> _districtUrdu = {
  'Lahore': 'لاہور',
  'Faisalabad': 'فیصل آباد',
  'Multan': 'ملتان',
  'Rawalpindi': 'راولپنڈی',
  'Sargodha': 'سرگودھا',
  'Gujranwala': 'گوجرانوالہ',
  'Bahawalpur': 'بہاولپور',
  'Sahiwal': 'ساہیوال',
  'Rahim Yar Khan': 'رحیم یار خان',
  'Dera Ghazi Khan': 'ڈیرہ غازی خان',
  'Jhang': 'جھنگ',
  'Okara': 'اوکاڑہ',
  'Sialkot': 'سیالکوٹ',
  'Bahawalnagar': 'بہاولنگر',
  // market towns outside the forecast districts
  'Vehari': 'وہاڑی',
  'Bhakkar': 'بھکر',
  'Layyah': 'لیہ',
  'Khanewal': 'خانیوال',
  'Pakpattan': 'پاکپتن',
  'Lodhran': 'لودھراں',
  'Rajanpur': 'راجن پور',
  'Chakwal': 'چکوال',
  'Jhelum': 'جہلم',
  'Mianwali': 'میانوالی',
  'Kot Addu': 'کوٹ ادو',
  'Nankana Sahib': 'ننکانہ صاحب',
  'Sheikhupura': 'شیخوپورہ',
  'Chiniot': 'چنیوٹ',
  'Talagang': 'تلہ گنگ',
  'Hafizabad': 'حافظ آباد',
  'Wazirabad': 'وزیرآباد',
  'Attock': 'اٹک',
  'Gujrat': 'گجرات',
  'Khushab': 'خوشاب',
  'Taunsa': 'تونسہ',
  'Burewala': 'بورے والا',
  'Arifwala': 'عارف والا',
  'Haroonabad': 'ہارون آباد',
  'Gujar Khan': 'گوجر خان',
  'Mailsi': 'میلسی',
  'Kahror Pakka': 'کہروڑ پکا',
  'Chichawatni': 'چیچہ وطنی',
  'Jalalpur Pirwala': 'جلال پور پیر والا',
  'Jampur': 'جام پور',
  'Chak Jhumra': 'چک جھمرہ',
  'Tandlianwala': 'تاندلیانوالہ',
  'Kalur Kot': 'کلور کوٹ',
  'Fort Abbas': 'فورٹ عباس',
  'Abdul Hakim': 'عبدالحکیم',
  'Sangla Hill': 'سانگلہ ہل',
  'Hazro': 'حضرو',
  'Sarai Alamgir': 'سرائے عالمگیر',
  'Jauharabad': 'جوہرآباد',
  'Qadirpur Ran': 'قادر پور راں',
  'Kot Momin': 'کوٹ مومن',
};

extension Labels on AppLocalizations {
  String district(String name) => localeName == 'ur' ? _districtUrdu[name] ?? name : name;

  /// "Okara Mandi" is shown as the town's Urdu name followed by منڈی; the English
  /// name stays the key sent to the server.
  String mandiName(String name) {
    const suffix = ' Mandi';
    if (localeName != 'ur' || !name.endsWith(suffix)) return name;
    final town = _districtUrdu[name.substring(0, name.length - suffix.length)];
    return town == null ? name : '$town منڈی';
  }

  String cropName(String key) => switch (key) {
    'wheat' => crop_wheat,
    'rice' => crop_rice,
    'cotton' => crop_cotton,
    'maize' => crop_maize,
    'sugarcane' => crop_sugarcane,
    'potato' => crop_potato,
    'tomato' => crop_tomato,
    'mango' => crop_mango,
    _ => key,
  };

  String listingStatus(String key) => switch (key) {
    'open' => lot_open,
    'awarded' => lot_awarded,
    'expired' => lot_expired,
    'cancelled' => lot_cancelled,
    _ => key,
  };

  String escrowStatus(String key) => switch (key) {
    'awaiting_payment' => deal_awaiting_payment,
    'funded' => deal_funded,
    'delivered' => deal_delivered,
    'released' => deal_released,
    'disputed' => deal_disputed,
    'refunded' => deal_refunded,
    'cancelled' => deal_cancelled,
    _ => key,
  };

  String escrowAction(String key) => switch (key) {
    'fund' => act_fund,
    'cancel' => act_cancel,
    'deliver' => act_deliver,
    'confirm' => act_confirm,
    'dispute' => act_dispute,
    'release' => act_release,
    'refund' => act_refund,
    _ => key,
  };

  String seasonName(String key) => key == 'rabi' ? season_rabi : season_kharif;

  String rating(String key) => switch (key) {
    'good' => rating_good,
    'weak' => rating_weak,
    _ => rating_typical,
  };

  String soilTarget(String key) => switch (key) {
    'ph' => soil_ph,
    'nitrogen_pct' => soil_nitrogen,
    _ => soil_moisture,
  };

  String soilCategory(String key, String fallback) => switch (key) {
    'acidic' => soilCat_acidic,
    'neutral' => soilCat_neutral,
    'slightly_alkaline' => soilCat_slightly_alkaline,
    'strongly_alkaline' => soilCat_strongly_alkaline,
    'low' => soilCat_low,
    'medium' => soilCat_medium,
    'high' => soilCat_high,
    'dry' => soilCat_dry,
    'moderate' => soilCat_moderate,
    'moist' => soilCat_moist,
    _ => fallback,
  };

  String feature(String key, String fallback) => switch (key) {
    'tmean' => feat_tmean,
    'tmax' => feat_tmax,
    'tmin' => feat_tmin,
    'dtr' => feat_dtr,
    'rain_total' => feat_rain_total,
    'rain_days' => feat_rain_days,
    'solar' => feat_solar,
    'hot_days35' => feat_hot_days35,
    'hot_days40' => feat_hot_days40,
    'tmax_late' => feat_tmax_late,
    'rain_late' => feat_rain_late,
    'tmin_early' => feat_tmin_early,
    'ph' => feat_ph,
    'nitrogen_pct' => feat_nitrogen_pct,
    'moisture_pct' => feat_moisture_pct,
    'lag1' => feat_lag1,
    'lag3_mean' => feat_lag3_mean,
    _ => fallback,
  };

  String demoInput(String key) => switch (key) {
    'weather' => demoInput_weather,
    'yields' => demoInput_yields,
    'soil' => demoInput_soil,
    'prices' => demoInput_prices,
    'mandis' => demoInput_mandis,
    'road_graph' => demoInput_road_graph,
    'road_roughness' => demoInput_road_roughness,
    'assumed_yields' => demoInput_assumed_yields,
    _ => key,
  };

  String routeTag(String key) => switch (key) {
    'fastest' => tag_fastest,
    'shortest' => tag_shortest,
    'gentlest' => tag_gentlest,
    'freshest' => tag_freshest,
    _ => key,
  };
}

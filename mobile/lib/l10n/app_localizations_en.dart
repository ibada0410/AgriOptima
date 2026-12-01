// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AgriOptima';

  @override
  String get acreInches => 'acre-inches';

  @override
  String get warningsTitle => 'Please note';

  @override
  String get demoBadge => 'Demo data';

  @override
  String get demoStrip => 'Demo data. Not real farm advice.';

  @override
  String get demoTitle => 'About demo data';

  @override
  String get demoExplain =>
      'Some numbers come from made-up or assumed data. Use them to try the app, not to make real decisions.';

  @override
  String get demoInput_weather => 'Weather history';

  @override
  String get demoInput_yields => 'Crop yields';

  @override
  String get demoInput_soil => 'Soil samples';

  @override
  String get demoInput_prices => 'Market prices';

  @override
  String get demoInput_mandis => 'Market locations and crops';

  @override
  String get demoInput_road_graph => 'Road map';

  @override
  String get demoInput_road_roughness => 'Road roughness';

  @override
  String get demoInput_assumed_yields => 'Vegetable yields';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Try again';

  @override
  String get offlineShowing => 'Offline: showing saved results';

  @override
  String lastUpdated(String time) {
    return 'Last updated $time';
  }

  @override
  String get errorOffline =>
      'Cannot reach the server. Check your internet and the server address in Settings.';

  @override
  String get errorServer => 'The server has a problem. Please try again later.';

  @override
  String get errorNotReady =>
      'The server is not ready yet. Its models need to be prepared.';

  @override
  String get errorUnauthorized => 'Please log in again.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get welcomeTitle => 'Grow smarter';

  @override
  String get welcomeBody =>
      'Check your soil, choose crops, plan your land and find the best market for your harvest.';

  @override
  String get welcomeSoil => 'Soil health for your own field';

  @override
  String get welcomePlan => 'Planting plan within your budget and water';

  @override
  String get welcomeSell => 'Best mandi and road for your produce';

  @override
  String get getStarted => 'Create account';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Create account';

  @override
  String get logout => 'Log out';

  @override
  String get username => 'Phone number or user name';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get displayName => 'Your name';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get noAccount => 'I am new here';

  @override
  String get usernameInvalid =>
      'Use at least 3 letters or digits, without spaces';

  @override
  String get passwordShort => 'Password needs at least 8 characters';

  @override
  String get fieldRequired => 'Please fill this in';

  @override
  String get invalidNumber => 'Enter a number';

  @override
  String get mustBePositive => 'Enter a number above zero';

  @override
  String get serverSettings => 'Server settings';

  @override
  String get navHome => 'Home';

  @override
  String get navCrops => 'Crops';

  @override
  String get navPlan => 'Plan';

  @override
  String get navSell => 'Sell';

  @override
  String get navPrices => 'Prices';

  @override
  String get settings => 'Settings';

  @override
  String get apiUrl => 'Server address';

  @override
  String get apiUrlHelp =>
      'Example for a phone on your Wi-Fi: http://192.168.1.20:8000';

  @override
  String get testConnection => 'Test connection';

  @override
  String get connectionOk => 'Connected';

  @override
  String get connectionDegraded => 'Connected, but some models are missing';

  @override
  String get connectionFailed => 'Could not connect';

  @override
  String get saved => 'Saved';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get areaUnit => 'Land unit';

  @override
  String get acre => 'acre';

  @override
  String get acres => 'Acres';

  @override
  String get hectare => 'hectare';

  @override
  String get hectares => 'Hectares';

  @override
  String get yieldUnit => 'Yield unit';

  @override
  String get maundPerAcre => 'maund/acre';

  @override
  String get tonnePerHectare => 't/ha';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get maundNote => '1 maund = 40 kg';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get myFarms => 'My farms';

  @override
  String get addFarm => 'Add farm';

  @override
  String get editFarm => 'Edit farm';

  @override
  String get farmName => 'Farm name';

  @override
  String farmArea(String unit) {
    return 'Land area ($unit)';
  }

  @override
  String get tapMap => 'Tap the map to drop a pin on your field';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationDenied =>
      'Location permission was not given. Tap the map instead.';

  @override
  String get locationOff => 'Location is turned off on this phone.';

  @override
  String get locationFailed =>
      'Could not find your location. Tap the map instead.';

  @override
  String get pickLocation => 'Please put a pin on your field';

  @override
  String get saveFarm => 'Save farm';

  @override
  String get deleteFarm => 'Delete farm';

  @override
  String deleteConfirm(String name) {
    return 'Delete $name? This cannot be undone.';
  }

  @override
  String get noFarmTitle => 'No farm yet';

  @override
  String get noFarmBody =>
      'Add your farm to see soil health, crop advice and market routes.';

  @override
  String nearDistrict(String district) {
    return 'Near $district';
  }

  @override
  String get chooseFarm => 'Choose farm';

  @override
  String get soilHealth => 'Soil health';

  @override
  String get soilReport => 'Soil report';

  @override
  String get bestCropSeason => 'Best crop this season';

  @override
  String get bestPriceToday => 'Best mandi price';

  @override
  String get seeDetails => 'See details';

  @override
  String get season_rabi => 'Rabi (winter)';

  @override
  String get season_kharif => 'Kharif (summer)';

  @override
  String get soil_ph => 'Soil pH';

  @override
  String get soil_nitrogen => 'Nitrogen';

  @override
  String get soil_moisture => 'Moisture';

  @override
  String uncertainty(String value) {
    return 'Likely within ± $value';
  }

  @override
  String nearestSample(String km) {
    return 'Nearest soil sample: $km km';
  }

  @override
  String get outsideArea =>
      'Your field is outside the sampled area, so these values are rough guesses.';

  @override
  String get soilCat_acidic =>
      'Acidic. Unusual for Punjab; consider a soil test.';

  @override
  String get soilCat_neutral => 'Neutral. Good for most crops.';

  @override
  String get soilCat_slightly_alkaline =>
      'Slightly alkaline, typical for Punjab.';

  @override
  String get soilCat_strongly_alkaline =>
      'Strongly alkaline. Some crops may struggle; ask about gypsum.';

  @override
  String get soilCat_low =>
      'Low nitrogen. Your crop will likely need fertiliser.';

  @override
  String get soilCat_medium => 'Moderate nitrogen.';

  @override
  String get soilCat_high => 'Good nitrogen level.';

  @override
  String get soilCat_dry => 'Dry soil. Plan irrigation early.';

  @override
  String get soilCat_moderate => 'Moderate moisture.';

  @override
  String get soilCat_moist => 'Moist soil. Watch for standing water.';

  @override
  String get mapLayer => 'Map colours';

  @override
  String get layerOff => 'Off';

  @override
  String get layerLow => 'Low';

  @override
  String get layerHigh => 'High';

  @override
  String get cropAdvice => 'Crop advice';

  @override
  String forecastFor(String year) {
    return 'Forecast for $year';
  }

  @override
  String get suitability => 'Suitability';

  @override
  String get suitabilityHelp =>
      '1.00 is usual for the crop. Higher means it does well here.';

  @override
  String get rating_good => 'Good';

  @override
  String get rating_typical => 'Usual';

  @override
  String get rating_weak => 'Weak';

  @override
  String get yieldRange => 'Expected yield range';

  @override
  String get low => 'Low';

  @override
  String get expected => 'Expected';

  @override
  String get high => 'High';

  @override
  String get whyTitle => 'Why this yield?';

  @override
  String driverRaised(String factor, String amount) {
    return '$factor raised yield by $amount';
  }

  @override
  String driverLowered(String factor, String amount) {
    return '$factor lowered yield by $amount';
  }

  @override
  String get inputsUsed => 'Information used';

  @override
  String get feat_tmean => 'Season temperature';

  @override
  String get feat_tmax => 'Daytime heat';

  @override
  String get feat_tmin => 'Night temperature';

  @override
  String get feat_dtr => 'Day-night difference';

  @override
  String get feat_rain_total => 'Season rain';

  @override
  String get feat_rain_days => 'Rainy days';

  @override
  String get feat_solar => 'Sunshine';

  @override
  String get feat_hot_days35 => 'Days above 35°C';

  @override
  String get feat_hot_days40 => 'Days above 40°C';

  @override
  String get feat_tmax_late => 'Late-season heat';

  @override
  String get feat_rain_late => 'Late-season rain';

  @override
  String get feat_tmin_early => 'Early-season nights';

  @override
  String get feat_ph => 'Soil pH';

  @override
  String get feat_nitrogen_pct => 'Soil nitrogen';

  @override
  String get feat_moisture_pct => 'Soil moisture';

  @override
  String get feat_lag1 => 'Last year\'s harvest';

  @override
  String get feat_lag3_mean => 'Recent 3-year harvests';

  @override
  String get crop_wheat => 'Wheat';

  @override
  String get crop_rice => 'Rice (paddy)';

  @override
  String get crop_cotton => 'Cotton (phutti)';

  @override
  String get crop_maize => 'Maize';

  @override
  String get crop_sugarcane => 'Sugarcane';

  @override
  String get crop_potato => 'Potato';

  @override
  String get crop_tomato => 'Tomato';

  @override
  String get crop_mango => 'Mango';

  @override
  String get planTitle => 'Planting plan';

  @override
  String get season => 'Season';

  @override
  String landToPlant(String unit) {
    return 'Land to plant ($unit)';
  }

  @override
  String get budget => 'Money available (Rs)';

  @override
  String get waterAvailable => 'Water available (acre-inches)';

  @override
  String get waterHelp =>
      'Total for the season. One acre-inch covers one acre one inch deep.';

  @override
  String get riskTitle => 'How careful should the plan be?';

  @override
  String get riskLow => 'Aim for profit';

  @override
  String get riskHigh => 'Play safe';

  @override
  String get moreOptions => 'More options';

  @override
  String maxShare(String percent) {
    return 'At most $percent% of land for one crop';
  }

  @override
  String get includeVegetables => 'Include potato and tomato';

  @override
  String get includeVegetablesHelp =>
      'Their yields come from district records, not from a forecast.';

  @override
  String get makePlan => 'Make my plan';

  @override
  String get yourPlan => 'Your plan';

  @override
  String get expectedProfit => 'Expected profit';

  @override
  String get profitBadYear => 'Bad year';

  @override
  String get profitNormalYear => 'Normal year';

  @override
  String get profitGoodYear => 'Good year';

  @override
  String get whatLimits => 'What limits you';

  @override
  String get limit_land => 'All your land is used.';

  @override
  String get limit_capital => 'Your money limits this plan.';

  @override
  String get limit_water => 'Your water limits this plan.';

  @override
  String limit_diversity(String crop) {
    return '$crop reached the one-crop limit.';
  }

  @override
  String limit_crop_max(String crop) {
    return '$crop reached your maximum.';
  }

  @override
  String limit_crop_min(String crop) {
    return '$crop is held at your minimum.';
  }

  @override
  String shadow_land(String amount) {
    return 'One more acre could add about $amount.';
  }

  @override
  String shadow_capital(String amount) {
    return 'Each extra Rs 1,000 could add about $amount.';
  }

  @override
  String shadow_water(String amount) {
    return 'One more acre-inch of water could add about $amount.';
  }

  @override
  String get nothingLimits =>
      'Nothing limits this plan. More land, money or water would not add profit.';

  @override
  String idleLand(String area) {
    return '$area left unplanted';
  }

  @override
  String usedOf(String used, String limit) {
    return 'Used $used of $limit';
  }

  @override
  String get money => 'Money';

  @override
  String get water => 'Water';

  @override
  String get land => 'Land';

  @override
  String get savePlan => 'Save this plan';

  @override
  String get planSaved => 'Plan saved';

  @override
  String get infeasible => 'No plan is possible with these limits';

  @override
  String get nothingToPlant =>
      'Planting would lose money or you have no budget, so nothing is planted.';

  @override
  String get assumptions => 'What this assumes';

  @override
  String get sellTitle => 'Sell produce';

  @override
  String get crop => 'Crop';

  @override
  String get quantityMaunds => 'Quantity (maunds)';

  @override
  String get preset_balanced => 'Balanced';

  @override
  String get preset_fastest => 'Fastest';

  @override
  String get preset_cheapest => 'Cheapest';

  @override
  String get preset_gentlest => 'Gentlest road';

  @override
  String get preset_freshest => 'Freshest';

  @override
  String get advanced => 'Fine tuning';

  @override
  String get weightDistance => 'Distance matters';

  @override
  String get weightTime => 'Time matters';

  @override
  String get weightRough => 'Smooth road matters';

  @override
  String get weightSpoil => 'Freshness matters';

  @override
  String get findMarkets => 'Find best markets';

  @override
  String get topMarkets => 'Best markets for you';

  @override
  String get netIncome => 'You could keep';

  @override
  String pricePerMaund(String price) {
    return '$price per maund';
  }

  @override
  String priceAsOf(String date) {
    return 'Price on $date';
  }

  @override
  String get saleValue => 'Sale value';

  @override
  String get transportCost => 'Transport';

  @override
  String get spoilage => 'Spoilage';

  @override
  String get distance => 'Distance';

  @override
  String km(String km) {
    return '$km km';
  }

  @override
  String get travelTime => 'Travel time';

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get arrival => 'Arrive about';

  @override
  String get valueLost => 'Value lost';

  @override
  String get showOptions => 'Compare route choices';

  @override
  String get routeOptions => 'Route choices';

  @override
  String get tag_fastest => 'Fastest';

  @override
  String get tag_shortest => 'Shortest';

  @override
  String get tag_gentlest => 'Smoothest';

  @override
  String get tag_freshest => 'Freshest';

  @override
  String get otherRoute => 'Middle choice';

  @override
  String get mandiLocationNote =>
      'Some market locations are approximate (town centre).';

  @override
  String get marketTitle => 'Market prices';

  @override
  String get market => 'Market';

  @override
  String get allMandis => 'All markets';

  @override
  String get latestPrices => 'Latest prices (per maund)';

  @override
  String get noPrices => 'No prices for this crop yet.';

  @override
  String priceChartTitle(String mandi) {
    return 'Price per maund: $mandi';
  }

  @override
  String get noData => 'Nothing to show yet.';

  @override
  String get mandiTitle => 'Digital mandi';

  @override
  String get mandiTeaser =>
      'Offer your produce and let buyers bid. Practice mode: no money moves.';

  @override
  String get mandiPractice =>
      'Practice mode: no money is held or moved, and no sale here is binding.';

  @override
  String get mandiOpen => 'Open lots';

  @override
  String get mandiSelling => 'My lots';

  @override
  String get mandiBidding => 'My bids';

  @override
  String get mandiDeals => 'My deals';

  @override
  String get mandiSellLot => 'Sell a lot';

  @override
  String get mandiEmpty => 'Nothing here yet.';

  @override
  String get mandiNoDeals => 'No deals yet. A deal appears when a bid wins.';

  @override
  String get mandiListing => 'Lot';

  @override
  String mandiMaunds(String amount) {
    return '$amount maunds';
  }

  @override
  String mandiReserve(String price) {
    return 'Lowest price $price per maund';
  }

  @override
  String mandiBestBid(String price) {
    return 'Best bid $price per maund';
  }

  @override
  String get mandiNoBids => 'No bids yet';

  @override
  String mandiEnds(String time) {
    return 'ends $time';
  }

  @override
  String get mandiYourBid => 'Your bid';

  @override
  String get mandiPriceField => 'Price per maund (Rs)';

  @override
  String mandiMinimum(String price) {
    return 'At least $price';
  }

  @override
  String get mandiPlaceBid => 'Place bid';

  @override
  String mandiConfirmBid(String price) {
    return 'Bid $price per maund?';
  }

  @override
  String get mandiAccept => 'Accept the best bid';

  @override
  String mandiConfirmAccept(String price) {
    return 'Sell at $price per maund? This cannot be undone.';
  }

  @override
  String get mandiWithdraw => 'Withdraw lot';

  @override
  String mandiConfirmStep(String step) {
    return '$step?';
  }

  @override
  String get mandiSeeDeals => 'This lot has a deal: see “My deals”.';

  @override
  String mandiBids(String count) {
    return 'Bids ($count)';
  }

  @override
  String get mandiYou => 'You';

  @override
  String mandiYouBuy(String name) {
    return 'You are buying from $name';
  }

  @override
  String mandiYouSell(String name) {
    return 'You are selling to $name';
  }

  @override
  String get mandiReserveField => 'Lowest price per maund (Rs)';

  @override
  String get mandiDistrict => 'District';

  @override
  String get mandiDuration => 'Bidding stays open for';

  @override
  String mandiDays(String count) {
    return '$count day(s)';
  }

  @override
  String get mandiNote => 'Note for buyers (optional)';

  @override
  String get mandiPublish => 'Publish lot';

  @override
  String get lot_open => 'Open';

  @override
  String get lot_awarded => 'Sold';

  @override
  String get lot_expired => 'Ended without bids';

  @override
  String get lot_cancelled => 'Withdrawn';

  @override
  String get deal_awaiting_payment => 'Waiting for the buyer\'s payment';

  @override
  String get deal_funded => 'Marked as paid; waiting for delivery';

  @override
  String get deal_delivered => 'Marked as delivered; buyer to confirm';

  @override
  String get deal_released => 'Completed';

  @override
  String get deal_disputed => 'Disputed';

  @override
  String get deal_refunded => 'Refunded';

  @override
  String get deal_cancelled => 'Cancelled';

  @override
  String get act_fund => 'Record payment';

  @override
  String get act_cancel => 'Cancel deal';

  @override
  String get act_deliver => 'Mark as delivered';

  @override
  String get act_confirm => 'Goods received';

  @override
  String get act_dispute => 'Report a problem';

  @override
  String get act_release => 'Release to seller';

  @override
  String get act_refund => 'Refund the buyer';

  @override
  String get homeHeroLine => 'What would you like to do today?';

  @override
  String get welcomeKicker => 'Soil to sale, in one app';

  @override
  String get quickSoil => 'Soil';
}

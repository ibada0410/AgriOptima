import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AgriOptima'**
  String get appTitle;

  /// No description provided for @acreInches.
  ///
  /// In en, this message translates to:
  /// **'acre-inches'**
  String get acreInches;

  /// No description provided for @warningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Please note'**
  String get warningsTitle;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get demoBadge;

  /// No description provided for @demoStrip.
  ///
  /// In en, this message translates to:
  /// **'Demo data. Not real farm advice.'**
  String get demoStrip;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'About demo data'**
  String get demoTitle;

  /// No description provided for @demoExplain.
  ///
  /// In en, this message translates to:
  /// **'Some numbers come from made-up or assumed data. Use them to try the app, not to make real decisions.'**
  String get demoExplain;

  /// No description provided for @demoInput_weather.
  ///
  /// In en, this message translates to:
  /// **'Weather history'**
  String get demoInput_weather;

  /// No description provided for @demoInput_yields.
  ///
  /// In en, this message translates to:
  /// **'Crop yields'**
  String get demoInput_yields;

  /// No description provided for @demoInput_soil.
  ///
  /// In en, this message translates to:
  /// **'Soil samples'**
  String get demoInput_soil;

  /// No description provided for @demoInput_prices.
  ///
  /// In en, this message translates to:
  /// **'Market prices'**
  String get demoInput_prices;

  /// No description provided for @demoInput_mandis.
  ///
  /// In en, this message translates to:
  /// **'Market locations and crops'**
  String get demoInput_mandis;

  /// No description provided for @demoInput_road_graph.
  ///
  /// In en, this message translates to:
  /// **'Road map'**
  String get demoInput_road_graph;

  /// No description provided for @demoInput_road_roughness.
  ///
  /// In en, this message translates to:
  /// **'Road roughness'**
  String get demoInput_road_roughness;

  /// No description provided for @demoInput_assumed_yields.
  ///
  /// In en, this message translates to:
  /// **'Vegetable yields'**
  String get demoInput_assumed_yields;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @offlineShowing.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved results'**
  String get offlineShowing;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {time}'**
  String lastUpdated(String time);

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your internet and the server address in Settings.'**
  String get errorOffline;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server has a problem. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorNotReady.
  ///
  /// In en, this message translates to:
  /// **'The server is not ready yet. Its models need to be prepared.'**
  String get errorNotReady;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow smarter'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Check your soil, choose crops, plan your land and find the best market for your harvest.'**
  String get welcomeBody;

  /// No description provided for @welcomeSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil health for your own field'**
  String get welcomeSoil;

  /// No description provided for @welcomePlan.
  ///
  /// In en, this message translates to:
  /// **'Planting plan within your budget and water'**
  String get welcomePlan;

  /// No description provided for @welcomeSell.
  ///
  /// In en, this message translates to:
  /// **'Best mandi and road for your produce'**
  String get welcomeSell;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get getStarted;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Phone number or user name'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayName;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'I am new here'**
  String get noAccount;

  /// No description provided for @usernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use at least 3 letters or digits, without spaces'**
  String get usernameInvalid;

  /// No description provided for @passwordShort.
  ///
  /// In en, this message translates to:
  /// **'Password needs at least 8 characters'**
  String get passwordShort;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in'**
  String get fieldRequired;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get invalidNumber;

  /// No description provided for @mustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above zero'**
  String get mustBePositive;

  /// No description provided for @serverSettings.
  ///
  /// In en, this message translates to:
  /// **'Server settings'**
  String get serverSettings;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCrops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get navCrops;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get navSell;

  /// No description provided for @navPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get navPrices;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @apiUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get apiUrl;

  /// No description provided for @apiUrlHelp.
  ///
  /// In en, this message translates to:
  /// **'Example for a phone on your Wi-Fi: http://192.168.1.20:8000'**
  String get apiUrlHelp;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testConnection;

  /// No description provided for @connectionOk.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionOk;

  /// No description provided for @connectionDegraded.
  ///
  /// In en, this message translates to:
  /// **'Connected, but some models are missing'**
  String get connectionDegraded;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get connectionFailed;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @areaUnit.
  ///
  /// In en, this message translates to:
  /// **'Land unit'**
  String get areaUnit;

  /// No description provided for @acre.
  ///
  /// In en, this message translates to:
  /// **'acre'**
  String get acre;

  /// No description provided for @acres.
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get acres;

  /// No description provided for @hectare.
  ///
  /// In en, this message translates to:
  /// **'hectare'**
  String get hectare;

  /// No description provided for @hectares.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get hectares;

  /// No description provided for @yieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Yield unit'**
  String get yieldUnit;

  /// No description provided for @maundPerAcre.
  ///
  /// In en, this message translates to:
  /// **'maund/acre'**
  String get maundPerAcre;

  /// No description provided for @tonnePerHectare.
  ///
  /// In en, this message translates to:
  /// **'t/ha'**
  String get tonnePerHectare;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @maundNote.
  ///
  /// In en, this message translates to:
  /// **'1 maund = 40 kg'**
  String get maundNote;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @myFarms.
  ///
  /// In en, this message translates to:
  /// **'My farms'**
  String get myFarms;

  /// No description provided for @addFarm.
  ///
  /// In en, this message translates to:
  /// **'Add farm'**
  String get addFarm;

  /// No description provided for @editFarm.
  ///
  /// In en, this message translates to:
  /// **'Edit farm'**
  String get editFarm;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmName;

  /// No description provided for @farmArea.
  ///
  /// In en, this message translates to:
  /// **'Land area ({unit})'**
  String farmArea(String unit);

  /// No description provided for @tapMap.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to drop a pin on your field'**
  String get tapMap;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not given. Tap the map instead.'**
  String get locationDenied;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone.'**
  String get locationOff;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not find your location. Tap the map instead.'**
  String get locationFailed;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Please put a pin on your field'**
  String get pickLocation;

  /// No description provided for @saveFarm.
  ///
  /// In en, this message translates to:
  /// **'Save farm'**
  String get saveFarm;

  /// No description provided for @deleteFarm.
  ///
  /// In en, this message translates to:
  /// **'Delete farm'**
  String get deleteFarm;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This cannot be undone.'**
  String deleteConfirm(String name);

  /// No description provided for @noFarmTitle.
  ///
  /// In en, this message translates to:
  /// **'No farm yet'**
  String get noFarmTitle;

  /// No description provided for @noFarmBody.
  ///
  /// In en, this message translates to:
  /// **'Add your farm to see soil health, crop advice and market routes.'**
  String get noFarmBody;

  /// No description provided for @nearDistrict.
  ///
  /// In en, this message translates to:
  /// **'Near {district}'**
  String nearDistrict(String district);

  /// No description provided for @chooseFarm.
  ///
  /// In en, this message translates to:
  /// **'Choose farm'**
  String get chooseFarm;

  /// No description provided for @soilHealth.
  ///
  /// In en, this message translates to:
  /// **'Soil health'**
  String get soilHealth;

  /// No description provided for @soilReport.
  ///
  /// In en, this message translates to:
  /// **'Soil report'**
  String get soilReport;

  /// No description provided for @bestCropSeason.
  ///
  /// In en, this message translates to:
  /// **'Best crop this season'**
  String get bestCropSeason;

  /// No description provided for @bestPriceToday.
  ///
  /// In en, this message translates to:
  /// **'Best mandi price'**
  String get bestPriceToday;

  /// No description provided for @seeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get seeDetails;

  /// No description provided for @season_rabi.
  ///
  /// In en, this message translates to:
  /// **'Rabi (winter)'**
  String get season_rabi;

  /// No description provided for @season_kharif.
  ///
  /// In en, this message translates to:
  /// **'Kharif (summer)'**
  String get season_kharif;

  /// No description provided for @soil_ph.
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get soil_ph;

  /// No description provided for @soil_nitrogen.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen'**
  String get soil_nitrogen;

  /// No description provided for @soil_moisture.
  ///
  /// In en, this message translates to:
  /// **'Moisture'**
  String get soil_moisture;

  /// No description provided for @uncertainty.
  ///
  /// In en, this message translates to:
  /// **'Likely within ± {value}'**
  String uncertainty(String value);

  /// No description provided for @nearestSample.
  ///
  /// In en, this message translates to:
  /// **'Nearest soil sample: {km} km'**
  String nearestSample(String km);

  /// No description provided for @outsideArea.
  ///
  /// In en, this message translates to:
  /// **'Your field is outside the sampled area, so these values are rough guesses.'**
  String get outsideArea;

  /// No description provided for @soilCat_acidic.
  ///
  /// In en, this message translates to:
  /// **'Acidic. Unusual for Punjab; consider a soil test.'**
  String get soilCat_acidic;

  /// No description provided for @soilCat_neutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral. Good for most crops.'**
  String get soilCat_neutral;

  /// No description provided for @soilCat_slightly_alkaline.
  ///
  /// In en, this message translates to:
  /// **'Slightly alkaline, typical for Punjab.'**
  String get soilCat_slightly_alkaline;

  /// No description provided for @soilCat_strongly_alkaline.
  ///
  /// In en, this message translates to:
  /// **'Strongly alkaline. Some crops may struggle; ask about gypsum.'**
  String get soilCat_strongly_alkaline;

  /// No description provided for @soilCat_low.
  ///
  /// In en, this message translates to:
  /// **'Low nitrogen. Your crop will likely need fertiliser.'**
  String get soilCat_low;

  /// No description provided for @soilCat_medium.
  ///
  /// In en, this message translates to:
  /// **'Moderate nitrogen.'**
  String get soilCat_medium;

  /// No description provided for @soilCat_high.
  ///
  /// In en, this message translates to:
  /// **'Good nitrogen level.'**
  String get soilCat_high;

  /// No description provided for @soilCat_dry.
  ///
  /// In en, this message translates to:
  /// **'Dry soil. Plan irrigation early.'**
  String get soilCat_dry;

  /// No description provided for @soilCat_moderate.
  ///
  /// In en, this message translates to:
  /// **'Moderate moisture.'**
  String get soilCat_moderate;

  /// No description provided for @soilCat_moist.
  ///
  /// In en, this message translates to:
  /// **'Moist soil. Watch for standing water.'**
  String get soilCat_moist;

  /// No description provided for @mapLayer.
  ///
  /// In en, this message translates to:
  /// **'Map colours'**
  String get mapLayer;

  /// No description provided for @layerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get layerOff;

  /// No description provided for @layerLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get layerLow;

  /// No description provided for @layerHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get layerHigh;

  /// No description provided for @cropAdvice.
  ///
  /// In en, this message translates to:
  /// **'Crop advice'**
  String get cropAdvice;

  /// No description provided for @forecastFor.
  ///
  /// In en, this message translates to:
  /// **'Forecast for {year}'**
  String forecastFor(String year);

  /// No description provided for @suitability.
  ///
  /// In en, this message translates to:
  /// **'Suitability'**
  String get suitability;

  /// No description provided for @suitabilityHelp.
  ///
  /// In en, this message translates to:
  /// **'1.00 is usual for the crop. Higher means it does well here.'**
  String get suitabilityHelp;

  /// No description provided for @rating_good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rating_good;

  /// No description provided for @rating_typical.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get rating_typical;

  /// No description provided for @rating_weak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get rating_weak;

  /// No description provided for @yieldRange.
  ///
  /// In en, this message translates to:
  /// **'Expected yield range'**
  String get yieldRange;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @whyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why this yield?'**
  String get whyTitle;

  /// No description provided for @driverRaised.
  ///
  /// In en, this message translates to:
  /// **'{factor} raised yield by {amount}'**
  String driverRaised(String factor, String amount);

  /// No description provided for @driverLowered.
  ///
  /// In en, this message translates to:
  /// **'{factor} lowered yield by {amount}'**
  String driverLowered(String factor, String amount);

  /// No description provided for @inputsUsed.
  ///
  /// In en, this message translates to:
  /// **'Information used'**
  String get inputsUsed;

  /// No description provided for @feat_tmean.
  ///
  /// In en, this message translates to:
  /// **'Season temperature'**
  String get feat_tmean;

  /// No description provided for @feat_tmax.
  ///
  /// In en, this message translates to:
  /// **'Daytime heat'**
  String get feat_tmax;

  /// No description provided for @feat_tmin.
  ///
  /// In en, this message translates to:
  /// **'Night temperature'**
  String get feat_tmin;

  /// No description provided for @feat_dtr.
  ///
  /// In en, this message translates to:
  /// **'Day-night difference'**
  String get feat_dtr;

  /// No description provided for @feat_rain_total.
  ///
  /// In en, this message translates to:
  /// **'Season rain'**
  String get feat_rain_total;

  /// No description provided for @feat_rain_days.
  ///
  /// In en, this message translates to:
  /// **'Rainy days'**
  String get feat_rain_days;

  /// No description provided for @feat_solar.
  ///
  /// In en, this message translates to:
  /// **'Sunshine'**
  String get feat_solar;

  /// No description provided for @feat_hot_days35.
  ///
  /// In en, this message translates to:
  /// **'Days above 35°C'**
  String get feat_hot_days35;

  /// No description provided for @feat_hot_days40.
  ///
  /// In en, this message translates to:
  /// **'Days above 40°C'**
  String get feat_hot_days40;

  /// No description provided for @feat_tmax_late.
  ///
  /// In en, this message translates to:
  /// **'Late-season heat'**
  String get feat_tmax_late;

  /// No description provided for @feat_rain_late.
  ///
  /// In en, this message translates to:
  /// **'Late-season rain'**
  String get feat_rain_late;

  /// No description provided for @feat_tmin_early.
  ///
  /// In en, this message translates to:
  /// **'Early-season nights'**
  String get feat_tmin_early;

  /// No description provided for @feat_ph.
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get feat_ph;

  /// No description provided for @feat_nitrogen_pct.
  ///
  /// In en, this message translates to:
  /// **'Soil nitrogen'**
  String get feat_nitrogen_pct;

  /// No description provided for @feat_moisture_pct.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture'**
  String get feat_moisture_pct;

  /// No description provided for @feat_lag1.
  ///
  /// In en, this message translates to:
  /// **'Last year\'s harvest'**
  String get feat_lag1;

  /// No description provided for @feat_lag3_mean.
  ///
  /// In en, this message translates to:
  /// **'Recent 3-year harvests'**
  String get feat_lag3_mean;

  /// No description provided for @crop_wheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get crop_wheat;

  /// No description provided for @crop_rice.
  ///
  /// In en, this message translates to:
  /// **'Rice (paddy)'**
  String get crop_rice;

  /// No description provided for @crop_cotton.
  ///
  /// In en, this message translates to:
  /// **'Cotton (phutti)'**
  String get crop_cotton;

  /// No description provided for @crop_maize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get crop_maize;

  /// No description provided for @crop_sugarcane.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane'**
  String get crop_sugarcane;

  /// No description provided for @crop_potato.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get crop_potato;

  /// No description provided for @crop_tomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get crop_tomato;

  /// No description provided for @crop_mango.
  ///
  /// In en, this message translates to:
  /// **'Mango'**
  String get crop_mango;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Planting plan'**
  String get planTitle;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @landToPlant.
  ///
  /// In en, this message translates to:
  /// **'Land to plant ({unit})'**
  String landToPlant(String unit);

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Money available (Rs)'**
  String get budget;

  /// No description provided for @waterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Water available (acre-inches)'**
  String get waterAvailable;

  /// No description provided for @waterHelp.
  ///
  /// In en, this message translates to:
  /// **'Total for the season. One acre-inch covers one acre one inch deep.'**
  String get waterHelp;

  /// No description provided for @riskTitle.
  ///
  /// In en, this message translates to:
  /// **'How careful should the plan be?'**
  String get riskTitle;

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Aim for profit'**
  String get riskLow;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'Play safe'**
  String get riskHigh;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @maxShare.
  ///
  /// In en, this message translates to:
  /// **'At most {percent}% of land for one crop'**
  String maxShare(String percent);

  /// No description provided for @includeVegetables.
  ///
  /// In en, this message translates to:
  /// **'Include potato and tomato'**
  String get includeVegetables;

  /// No description provided for @includeVegetablesHelp.
  ///
  /// In en, this message translates to:
  /// **'Their yields come from district records, not from a forecast.'**
  String get includeVegetablesHelp;

  /// No description provided for @makePlan.
  ///
  /// In en, this message translates to:
  /// **'Make my plan'**
  String get makePlan;

  /// No description provided for @yourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get yourPlan;

  /// No description provided for @expectedProfit.
  ///
  /// In en, this message translates to:
  /// **'Expected profit'**
  String get expectedProfit;

  /// No description provided for @profitBadYear.
  ///
  /// In en, this message translates to:
  /// **'Bad year'**
  String get profitBadYear;

  /// No description provided for @profitNormalYear.
  ///
  /// In en, this message translates to:
  /// **'Normal year'**
  String get profitNormalYear;

  /// No description provided for @profitGoodYear.
  ///
  /// In en, this message translates to:
  /// **'Good year'**
  String get profitGoodYear;

  /// No description provided for @whatLimits.
  ///
  /// In en, this message translates to:
  /// **'What limits you'**
  String get whatLimits;

  /// No description provided for @limit_land.
  ///
  /// In en, this message translates to:
  /// **'All your land is used.'**
  String get limit_land;

  /// No description provided for @limit_capital.
  ///
  /// In en, this message translates to:
  /// **'Your money limits this plan.'**
  String get limit_capital;

  /// No description provided for @limit_water.
  ///
  /// In en, this message translates to:
  /// **'Your water limits this plan.'**
  String get limit_water;

  /// No description provided for @limit_diversity.
  ///
  /// In en, this message translates to:
  /// **'{crop} reached the one-crop limit.'**
  String limit_diversity(String crop);

  /// No description provided for @limit_crop_max.
  ///
  /// In en, this message translates to:
  /// **'{crop} reached your maximum.'**
  String limit_crop_max(String crop);

  /// No description provided for @limit_crop_min.
  ///
  /// In en, this message translates to:
  /// **'{crop} is held at your minimum.'**
  String limit_crop_min(String crop);

  /// No description provided for @shadow_land.
  ///
  /// In en, this message translates to:
  /// **'One more acre could add about {amount}.'**
  String shadow_land(String amount);

  /// No description provided for @shadow_capital.
  ///
  /// In en, this message translates to:
  /// **'Each extra Rs 1,000 could add about {amount}.'**
  String shadow_capital(String amount);

  /// No description provided for @shadow_water.
  ///
  /// In en, this message translates to:
  /// **'One more acre-inch of water could add about {amount}.'**
  String shadow_water(String amount);

  /// No description provided for @nothingLimits.
  ///
  /// In en, this message translates to:
  /// **'Nothing limits this plan. More land, money or water would not add profit.'**
  String get nothingLimits;

  /// No description provided for @idleLand.
  ///
  /// In en, this message translates to:
  /// **'{area} left unplanted'**
  String idleLand(String area);

  /// No description provided for @usedOf.
  ///
  /// In en, this message translates to:
  /// **'Used {used} of {limit}'**
  String usedOf(String used, String limit);

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @land.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get land;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save this plan'**
  String get savePlan;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved'**
  String get planSaved;

  /// No description provided for @infeasible.
  ///
  /// In en, this message translates to:
  /// **'No plan is possible with these limits'**
  String get infeasible;

  /// No description provided for @nothingToPlant.
  ///
  /// In en, this message translates to:
  /// **'Planting would lose money or you have no budget, so nothing is planted.'**
  String get nothingToPlant;

  /// No description provided for @assumptions.
  ///
  /// In en, this message translates to:
  /// **'What this assumes'**
  String get assumptions;

  /// No description provided for @sellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell produce'**
  String get sellTitle;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @quantityMaunds.
  ///
  /// In en, this message translates to:
  /// **'Quantity (maunds)'**
  String get quantityMaunds;

  /// No description provided for @preset_balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get preset_balanced;

  /// No description provided for @preset_fastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get preset_fastest;

  /// No description provided for @preset_cheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get preset_cheapest;

  /// No description provided for @preset_gentlest.
  ///
  /// In en, this message translates to:
  /// **'Gentlest road'**
  String get preset_gentlest;

  /// No description provided for @preset_freshest.
  ///
  /// In en, this message translates to:
  /// **'Freshest'**
  String get preset_freshest;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Fine tuning'**
  String get advanced;

  /// No description provided for @weightDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance matters'**
  String get weightDistance;

  /// No description provided for @weightTime.
  ///
  /// In en, this message translates to:
  /// **'Time matters'**
  String get weightTime;

  /// No description provided for @weightRough.
  ///
  /// In en, this message translates to:
  /// **'Smooth road matters'**
  String get weightRough;

  /// No description provided for @weightSpoil.
  ///
  /// In en, this message translates to:
  /// **'Freshness matters'**
  String get weightSpoil;

  /// No description provided for @findMarkets.
  ///
  /// In en, this message translates to:
  /// **'Find best markets'**
  String get findMarkets;

  /// No description provided for @topMarkets.
  ///
  /// In en, this message translates to:
  /// **'Best markets for you'**
  String get topMarkets;

  /// No description provided for @netIncome.
  ///
  /// In en, this message translates to:
  /// **'You could keep'**
  String get netIncome;

  /// No description provided for @pricePerMaund.
  ///
  /// In en, this message translates to:
  /// **'{price} per maund'**
  String pricePerMaund(String price);

  /// No description provided for @priceAsOf.
  ///
  /// In en, this message translates to:
  /// **'Price on {date}'**
  String priceAsOf(String date);

  /// No description provided for @saleValue.
  ///
  /// In en, this message translates to:
  /// **'Sale value'**
  String get saleValue;

  /// No description provided for @transportCost.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transportCost;

  /// No description provided for @spoilage.
  ///
  /// In en, this message translates to:
  /// **'Spoilage'**
  String get spoilage;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @km.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String km(String km);

  /// No description provided for @travelTime.
  ///
  /// In en, this message translates to:
  /// **'Travel time'**
  String get travelTime;

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutes(int hours, int minutes);

  /// No description provided for @arrival.
  ///
  /// In en, this message translates to:
  /// **'Arrive about'**
  String get arrival;

  /// No description provided for @valueLost.
  ///
  /// In en, this message translates to:
  /// **'Value lost'**
  String get valueLost;

  /// No description provided for @showOptions.
  ///
  /// In en, this message translates to:
  /// **'Compare route choices'**
  String get showOptions;

  /// No description provided for @routeOptions.
  ///
  /// In en, this message translates to:
  /// **'Route choices'**
  String get routeOptions;

  /// No description provided for @tag_fastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get tag_fastest;

  /// No description provided for @tag_shortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get tag_shortest;

  /// No description provided for @tag_gentlest.
  ///
  /// In en, this message translates to:
  /// **'Smoothest'**
  String get tag_gentlest;

  /// No description provided for @tag_freshest.
  ///
  /// In en, this message translates to:
  /// **'Freshest'**
  String get tag_freshest;

  /// No description provided for @otherRoute.
  ///
  /// In en, this message translates to:
  /// **'Middle choice'**
  String get otherRoute;

  /// No description provided for @mandiLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Some market locations are approximate (town centre).'**
  String get mandiLocationNote;

  /// No description provided for @marketTitle.
  ///
  /// In en, this message translates to:
  /// **'Market prices'**
  String get marketTitle;

  /// No description provided for @market.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get market;

  /// No description provided for @allMandis.
  ///
  /// In en, this message translates to:
  /// **'All markets'**
  String get allMandis;

  /// No description provided for @latestPrices.
  ///
  /// In en, this message translates to:
  /// **'Latest prices (per maund)'**
  String get latestPrices;

  /// No description provided for @noPrices.
  ///
  /// In en, this message translates to:
  /// **'No prices for this crop yet.'**
  String get noPrices;

  /// No description provided for @priceChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Price per maund: {mandi}'**
  String priceChartTitle(String mandi);

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet.'**
  String get noData;

  /// No description provided for @mandiTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital mandi'**
  String get mandiTitle;

  /// No description provided for @mandiTeaser.
  ///
  /// In en, this message translates to:
  /// **'Offer your produce and let buyers bid. Practice mode: no money moves.'**
  String get mandiTeaser;

  /// No description provided for @mandiPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice mode: no money is held or moved, and no sale here is binding.'**
  String get mandiPractice;

  /// No description provided for @mandiOpen.
  ///
  /// In en, this message translates to:
  /// **'Open lots'**
  String get mandiOpen;

  /// No description provided for @mandiSelling.
  ///
  /// In en, this message translates to:
  /// **'My lots'**
  String get mandiSelling;

  /// No description provided for @mandiBidding.
  ///
  /// In en, this message translates to:
  /// **'My bids'**
  String get mandiBidding;

  /// No description provided for @mandiDeals.
  ///
  /// In en, this message translates to:
  /// **'My deals'**
  String get mandiDeals;

  /// No description provided for @mandiSellLot.
  ///
  /// In en, this message translates to:
  /// **'Sell a lot'**
  String get mandiSellLot;

  /// No description provided for @mandiEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get mandiEmpty;

  /// No description provided for @mandiNoDeals.
  ///
  /// In en, this message translates to:
  /// **'No deals yet. A deal appears when a bid wins.'**
  String get mandiNoDeals;

  /// No description provided for @mandiListing.
  ///
  /// In en, this message translates to:
  /// **'Lot'**
  String get mandiListing;

  /// No description provided for @mandiMaunds.
  ///
  /// In en, this message translates to:
  /// **'{amount} maunds'**
  String mandiMaunds(String amount);

  /// No description provided for @mandiReserve.
  ///
  /// In en, this message translates to:
  /// **'Lowest price {price} per maund'**
  String mandiReserve(String price);

  /// No description provided for @mandiBestBid.
  ///
  /// In en, this message translates to:
  /// **'Best bid {price} per maund'**
  String mandiBestBid(String price);

  /// No description provided for @mandiNoBids.
  ///
  /// In en, this message translates to:
  /// **'No bids yet'**
  String get mandiNoBids;

  /// No description provided for @mandiEnds.
  ///
  /// In en, this message translates to:
  /// **'ends {time}'**
  String mandiEnds(String time);

  /// No description provided for @mandiYourBid.
  ///
  /// In en, this message translates to:
  /// **'Your bid'**
  String get mandiYourBid;

  /// No description provided for @mandiPriceField.
  ///
  /// In en, this message translates to:
  /// **'Price per maund (Rs)'**
  String get mandiPriceField;

  /// No description provided for @mandiMinimum.
  ///
  /// In en, this message translates to:
  /// **'At least {price}'**
  String mandiMinimum(String price);

  /// No description provided for @mandiPlaceBid.
  ///
  /// In en, this message translates to:
  /// **'Place bid'**
  String get mandiPlaceBid;

  /// No description provided for @mandiConfirmBid.
  ///
  /// In en, this message translates to:
  /// **'Bid {price} per maund?'**
  String mandiConfirmBid(String price);

  /// No description provided for @mandiAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept the best bid'**
  String get mandiAccept;

  /// No description provided for @mandiConfirmAccept.
  ///
  /// In en, this message translates to:
  /// **'Sell at {price} per maund? This cannot be undone.'**
  String mandiConfirmAccept(String price);

  /// No description provided for @mandiWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw lot'**
  String get mandiWithdraw;

  /// No description provided for @mandiConfirmStep.
  ///
  /// In en, this message translates to:
  /// **'{step}?'**
  String mandiConfirmStep(String step);

  /// No description provided for @mandiSeeDeals.
  ///
  /// In en, this message translates to:
  /// **'This lot has a deal: see “My deals”.'**
  String get mandiSeeDeals;

  /// No description provided for @mandiBids.
  ///
  /// In en, this message translates to:
  /// **'Bids ({count})'**
  String mandiBids(String count);

  /// No description provided for @mandiYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get mandiYou;

  /// No description provided for @mandiYouBuy.
  ///
  /// In en, this message translates to:
  /// **'You are buying from {name}'**
  String mandiYouBuy(String name);

  /// No description provided for @mandiYouSell.
  ///
  /// In en, this message translates to:
  /// **'You are selling to {name}'**
  String mandiYouSell(String name);

  /// No description provided for @mandiReserveField.
  ///
  /// In en, this message translates to:
  /// **'Lowest price per maund (Rs)'**
  String get mandiReserveField;

  /// No description provided for @mandiDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get mandiDistrict;

  /// No description provided for @mandiDuration.
  ///
  /// In en, this message translates to:
  /// **'Bidding stays open for'**
  String get mandiDuration;

  /// No description provided for @mandiDays.
  ///
  /// In en, this message translates to:
  /// **'{count} day(s)'**
  String mandiDays(String count);

  /// No description provided for @mandiNote.
  ///
  /// In en, this message translates to:
  /// **'Note for buyers (optional)'**
  String get mandiNote;

  /// No description provided for @mandiPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish lot'**
  String get mandiPublish;

  /// No description provided for @lot_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get lot_open;

  /// No description provided for @lot_awarded.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get lot_awarded;

  /// No description provided for @lot_expired.
  ///
  /// In en, this message translates to:
  /// **'Ended without bids'**
  String get lot_expired;

  /// No description provided for @lot_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get lot_cancelled;

  /// No description provided for @deal_awaiting_payment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the buyer\'s payment'**
  String get deal_awaiting_payment;

  /// No description provided for @deal_funded.
  ///
  /// In en, this message translates to:
  /// **'Marked as paid; waiting for delivery'**
  String get deal_funded;

  /// No description provided for @deal_delivered.
  ///
  /// In en, this message translates to:
  /// **'Marked as delivered; buyer to confirm'**
  String get deal_delivered;

  /// No description provided for @deal_released.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get deal_released;

  /// No description provided for @deal_disputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get deal_disputed;

  /// No description provided for @deal_refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get deal_refunded;

  /// No description provided for @deal_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get deal_cancelled;

  /// No description provided for @act_fund.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get act_fund;

  /// No description provided for @act_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel deal'**
  String get act_cancel;

  /// No description provided for @act_deliver.
  ///
  /// In en, this message translates to:
  /// **'Mark as delivered'**
  String get act_deliver;

  /// No description provided for @act_confirm.
  ///
  /// In en, this message translates to:
  /// **'Goods received'**
  String get act_confirm;

  /// No description provided for @act_dispute.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get act_dispute;

  /// No description provided for @act_release.
  ///
  /// In en, this message translates to:
  /// **'Release to seller'**
  String get act_release;

  /// No description provided for @act_refund.
  ///
  /// In en, this message translates to:
  /// **'Refund the buyer'**
  String get act_refund;

  /// No description provided for @homeHeroLine.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do today?'**
  String get homeHeroLine;

  /// No description provided for @welcomeKicker.
  ///
  /// In en, this message translates to:
  /// **'Soil to sale, in one app'**
  String get welcomeKicker;

  /// No description provided for @quickSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil'**
  String get quickSoil;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

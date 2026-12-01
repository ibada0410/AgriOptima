// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ایگری آپٹیما';

  @override
  String get acreInches => 'ایکڑ انچ';

  @override
  String get warningsTitle => 'توجہ دیں';

  @override
  String get demoBadge => 'نمونہ ڈیٹا';

  @override
  String get demoStrip => 'نمونہ ڈیٹا۔ یہ حقیقی زرعی مشورہ نہیں۔';

  @override
  String get demoTitle => 'نمونہ ڈیٹا کے بارے میں';

  @override
  String get demoExplain =>
      'کچھ اعداد فرضی ڈیٹا سے لیے گئے ہیں۔ ایپ آزمانے کے لیے استعمال کریں، حقیقی فیصلوں کے لیے نہیں۔';

  @override
  String get demoInput_weather => 'موسم کا ریکارڈ';

  @override
  String get demoInput_yields => 'فصل کی پیداوار';

  @override
  String get demoInput_soil => 'مٹی کے نمونے';

  @override
  String get demoInput_prices => 'منڈی کے بھاؤ';

  @override
  String get demoInput_mandis => 'منڈیوں کی جگہ اور فصلیں';

  @override
  String get demoInput_road_graph => 'سڑکوں کا نقشہ';

  @override
  String get demoInput_road_roughness => 'سڑک کی ناہمواری';

  @override
  String get demoInput_assumed_yields => 'سبزیوں کی پیداوار';

  @override
  String get close => 'بند کریں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get delete => 'حذف کریں';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get offlineShowing =>
      'انٹرنیٹ نہیں: محفوظ شدہ نتائج دکھائے جا رہے ہیں';

  @override
  String lastUpdated(String time) {
    return 'آخری تازہ کاری $time';
  }

  @override
  String get errorOffline =>
      'سرور سے رابطہ نہیں ہو سکا۔ انٹرنیٹ اور ترتیبات میں سرور کا پتہ چیک کریں۔';

  @override
  String get errorServer => 'سرور میں خرابی ہے۔ بعد میں کوشش کریں۔';

  @override
  String get errorNotReady =>
      'سرور ابھی تیار نہیں۔ اس کے ماڈل تیار کرنا ضروری ہے۔';

  @override
  String get errorUnauthorized => 'براہ کرم دوبارہ لاگ اِن کریں۔';

  @override
  String get errorGeneric => 'کچھ غلط ہو گیا۔';

  @override
  String get welcomeTitle => 'سمجھداری سے کاشت کریں';

  @override
  String get welcomeBody =>
      'اپنی مٹی دیکھیں، فصل چنیں، زمین کا منصوبہ بنائیں اور فصل کے لیے بہترین منڈی تلاش کریں۔';

  @override
  String get welcomeSoil => 'آپ کے اپنے کھیت کی مٹی کی صحت';

  @override
  String get welcomePlan => 'آپ کے بجٹ اور پانی کے مطابق کاشت کا منصوبہ';

  @override
  String get welcomeSell => 'آپ کی پیداوار کے لیے بہترین منڈی اور راستہ';

  @override
  String get getStarted => 'اکاؤنٹ بنائیں';

  @override
  String get login => 'لاگ اِن';

  @override
  String get register => 'اکاؤنٹ بنائیں';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get username => 'فون نمبر یا صارف نام';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get passwordHint => 'کم از کم 8 حروف';

  @override
  String get displayName => 'آپ کا نام';

  @override
  String get haveAccount => 'میرا اکاؤنٹ پہلے سے ہے';

  @override
  String get noAccount => 'میں نیا ہوں';

  @override
  String get usernameInvalid =>
      'بغیر خالی جگہ کے کم از کم 3 انگریزی حروف یا ہندسے لکھیں';

  @override
  String get passwordShort => 'پاس ورڈ کم از کم 8 حروف کا ہو';

  @override
  String get fieldRequired => 'یہ خانہ پُر کریں';

  @override
  String get invalidNumber => 'عدد لکھیں';

  @override
  String get mustBePositive => 'صفر سے بڑا عدد لکھیں';

  @override
  String get serverSettings => 'سرور کی ترتیبات';

  @override
  String get navHome => 'ہوم';

  @override
  String get navCrops => 'فصلیں';

  @override
  String get navPlan => 'منصوبہ';

  @override
  String get navSell => 'فروخت';

  @override
  String get navPrices => 'بھاؤ';

  @override
  String get settings => 'ترتیبات';

  @override
  String get apiUrl => 'سرور کا پتہ';

  @override
  String get apiUrlHelp =>
      'وائی فائی پر فون کے لیے مثال: http://192.168.1.20:8000';

  @override
  String get testConnection => 'رابطہ جانچیں';

  @override
  String get connectionOk => 'رابطہ ہو گیا';

  @override
  String get connectionDegraded => 'رابطہ ہو گیا، مگر کچھ ماڈل موجود نہیں';

  @override
  String get connectionFailed => 'رابطہ نہیں ہو سکا';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get language => 'زبان';

  @override
  String get languageSystem => 'فون کی زبان';

  @override
  String get areaUnit => 'زمین کی اکائی';

  @override
  String get acre => 'ایکڑ';

  @override
  String get acres => 'ایکڑ';

  @override
  String get hectare => 'ہیکٹر';

  @override
  String get hectares => 'ہیکٹر';

  @override
  String get yieldUnit => 'پیداوار کی اکائی';

  @override
  String get maundPerAcre => 'من فی ایکڑ';

  @override
  String get tonnePerHectare => 'ٹن فی ہیکٹر';

  @override
  String get theme => 'ظاہری شکل';

  @override
  String get themeSystem => 'خودکار';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'گہرا';

  @override
  String get maundNote => '1 من = 40 کلوگرام';

  @override
  String greeting(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get myFarms => 'میرے کھیت';

  @override
  String get addFarm => 'کھیت شامل کریں';

  @override
  String get editFarm => 'کھیت میں ترمیم';

  @override
  String get farmName => 'کھیت کا نام';

  @override
  String farmArea(String unit) {
    return 'رقبہ ($unit)';
  }

  @override
  String get tapMap => 'اپنے کھیت پر نشان لگانے کے لیے نقشے کو دبائیں';

  @override
  String get useMyLocation => 'میری موجودہ جگہ استعمال کریں';

  @override
  String get locationDenied => 'جگہ کی اجازت نہیں ملی۔ نقشے پر نشان لگائیں۔';

  @override
  String get locationOff => 'اس فون پر لوکیشن بند ہے۔';

  @override
  String get locationFailed =>
      'آپ کی جگہ معلوم نہیں ہو سکی۔ نقشے پر نشان لگائیں۔';

  @override
  String get pickLocation => 'اپنے کھیت پر نشان لگائیں';

  @override
  String get saveFarm => 'کھیت محفوظ کریں';

  @override
  String get deleteFarm => 'کھیت حذف کریں';

  @override
  String deleteConfirm(String name) {
    return '$name حذف کریں؟ یہ واپس نہیں ہو سکتا۔';
  }

  @override
  String get noFarmTitle => 'ابھی کوئی کھیت نہیں';

  @override
  String get noFarmBody =>
      'مٹی کی صحت، فصل کا مشورہ اور منڈی کا راستہ دیکھنے کے لیے اپنا کھیت شامل کریں۔';

  @override
  String nearDistrict(String district) {
    return '$district کے قریب';
  }

  @override
  String get chooseFarm => 'کھیت چنیں';

  @override
  String get soilHealth => 'مٹی کی صحت';

  @override
  String get soilReport => 'مٹی کی رپورٹ';

  @override
  String get bestCropSeason => 'اس موسم کی بہترین فصل';

  @override
  String get bestPriceToday => 'منڈی کا بہترین بھاؤ';

  @override
  String get seeDetails => 'تفصیل دیکھیں';

  @override
  String get season_rabi => 'ربیع (سردی)';

  @override
  String get season_kharif => 'خریف (گرمی)';

  @override
  String get soil_ph => 'مٹی کی پی ایچ';

  @override
  String get soil_nitrogen => 'نائٹروجن';

  @override
  String get soil_moisture => 'نمی';

  @override
  String uncertainty(String value) {
    return 'تقریباً ± $value کا فرق ممکن ہے';
  }

  @override
  String nearestSample(String km) {
    return 'مٹی کا قریب ترین نمونہ: $km کلومیٹر';
  }

  @override
  String get outsideArea =>
      'آپ کا کھیت نمونوں والے علاقے سے باہر ہے، اس لیے یہ اعداد صرف اندازہ ہیں۔';

  @override
  String get soilCat_acidic =>
      'تیزابی۔ پنجاب میں غیر معمولی؛ مٹی کا ٹیسٹ کروائیں۔';

  @override
  String get soilCat_neutral => 'معتدل۔ زیادہ تر فصلوں کے لیے اچھی۔';

  @override
  String get soilCat_slightly_alkaline =>
      'ہلکی کلراٹھی (الکلائن)، پنجاب میں عام ہے۔';

  @override
  String get soilCat_strongly_alkaline =>
      'زیادہ کلراٹھی۔ کچھ فصلوں کو مشکل ہو سکتی ہے؛ جپسم کے بارے میں پوچھیں۔';

  @override
  String get soilCat_low => 'نائٹروجن کم ہے۔ فصل کو کھاد کی ضرورت ہوگی۔';

  @override
  String get soilCat_medium => 'نائٹروجن درمیانی ہے۔';

  @override
  String get soilCat_high => 'نائٹروجن اچھی ہے۔';

  @override
  String get soilCat_dry => 'مٹی خشک ہے۔ آبپاشی جلد کریں۔';

  @override
  String get soilCat_moderate => 'نمی درمیانی ہے۔';

  @override
  String get soilCat_moist => 'مٹی نم ہے۔ پانی کھڑا نہ ہونے دیں۔';

  @override
  String get mapLayer => 'نقشے کے رنگ';

  @override
  String get layerOff => 'بند';

  @override
  String get layerLow => 'کم';

  @override
  String get layerHigh => 'زیادہ';

  @override
  String get cropAdvice => 'فصل کا مشورہ';

  @override
  String forecastFor(String year) {
    return '$year کا اندازہ';
  }

  @override
  String get suitability => 'موزونیت';

  @override
  String get suitabilityHelp =>
      '1.00 فصل کی عام سطح ہے۔ زیادہ کا مطلب ہے کہ یہاں فصل اچھی رہتی ہے۔';

  @override
  String get rating_good => 'اچھی';

  @override
  String get rating_typical => 'عام';

  @override
  String get rating_weak => 'کمزور';

  @override
  String get yieldRange => 'متوقع پیداوار کی حد';

  @override
  String get low => 'کم';

  @override
  String get expected => 'متوقع';

  @override
  String get high => 'زیادہ';

  @override
  String get whyTitle => 'یہ پیداوار کیوں؟';

  @override
  String driverRaised(String factor, String amount) {
    return '$factor نے پیداوار $amount بڑھائی';
  }

  @override
  String driverLowered(String factor, String amount) {
    return '$factor نے پیداوار $amount گھٹائی';
  }

  @override
  String get inputsUsed => 'استعمال شدہ معلومات';

  @override
  String get feat_tmean => 'موسم کا درجہ حرارت';

  @override
  String get feat_tmax => 'دن کی گرمی';

  @override
  String get feat_tmin => 'رات کا درجہ حرارت';

  @override
  String get feat_dtr => 'دن اور رات کا فرق';

  @override
  String get feat_rain_total => 'موسم کی بارش';

  @override
  String get feat_rain_days => 'بارش والے دن';

  @override
  String get feat_solar => 'دھوپ';

  @override
  String get feat_hot_days35 => '35 ڈگری سے گرم دن';

  @override
  String get feat_hot_days40 => '40 ڈگری سے گرم دن';

  @override
  String get feat_tmax_late => 'آخری دنوں کی گرمی';

  @override
  String get feat_rain_late => 'آخری دنوں کی بارش';

  @override
  String get feat_tmin_early => 'ابتدائی راتوں کا درجہ حرارت';

  @override
  String get feat_ph => 'مٹی کی پی ایچ';

  @override
  String get feat_nitrogen_pct => 'مٹی کی نائٹروجن';

  @override
  String get feat_moisture_pct => 'مٹی کی نمی';

  @override
  String get feat_lag1 => 'پچھلے سال کی پیداوار';

  @override
  String get feat_lag3_mean => 'پچھلے تین سال کی پیداوار';

  @override
  String get crop_wheat => 'گندم';

  @override
  String get crop_rice => 'دھان';

  @override
  String get crop_cotton => 'کپاس (پھٹی)';

  @override
  String get crop_maize => 'مکئی';

  @override
  String get crop_sugarcane => 'گنا';

  @override
  String get crop_potato => 'آلو';

  @override
  String get crop_tomato => 'ٹماٹر';

  @override
  String get crop_mango => 'آم';

  @override
  String get planTitle => 'کاشت کا منصوبہ';

  @override
  String get season => 'موسم';

  @override
  String landToPlant(String unit) {
    return 'کاشت کا رقبہ ($unit)';
  }

  @override
  String get budget => 'دستیاب رقم (روپے)';

  @override
  String get waterAvailable => 'دستیاب پانی (ایکڑ انچ)';

  @override
  String get waterHelp =>
      'پورے موسم کا کل پانی۔ ایک ایکڑ انچ ایک ایکڑ کو ایک انچ گہرا بھرتا ہے۔';

  @override
  String get riskTitle => 'منصوبہ کتنا محتاط ہو؟';

  @override
  String get riskLow => 'زیادہ منافع';

  @override
  String get riskHigh => 'محفوظ راستہ';

  @override
  String get moreOptions => 'مزید اختیارات';

  @override
  String maxShare(String percent) {
    return 'ایک فصل کو زیادہ سے زیادہ $percent% زمین';
  }

  @override
  String get includeVegetables => 'آلو اور ٹماٹر شامل کریں';

  @override
  String get includeVegetablesHelp =>
      'ان کی پیداوار ضلعی ریکارڈ سے لی گئی ہے، ماڈل کے اندازے سے نہیں۔';

  @override
  String get makePlan => 'میرا منصوبہ بنائیں';

  @override
  String get yourPlan => 'آپ کا منصوبہ';

  @override
  String get expectedProfit => 'متوقع منافع';

  @override
  String get profitBadYear => 'خراب سال';

  @override
  String get profitNormalYear => 'عام سال';

  @override
  String get profitGoodYear => 'اچھا سال';

  @override
  String get whatLimits => 'آپ کو کیا روکتا ہے';

  @override
  String get limit_land => 'آپ کی ساری زمین استعمال ہو گئی۔';

  @override
  String get limit_capital => 'رقم اس منصوبے کی حد ہے۔';

  @override
  String get limit_water => 'پانی اس منصوبے کی حد ہے۔';

  @override
  String limit_diversity(String crop) {
    return '$crop: ایک فصل کی حد پوری ہو گئی۔';
  }

  @override
  String limit_crop_max(String crop) {
    return '$crop: آپ کی زیادہ سے زیادہ حد پوری ہو گئی۔';
  }

  @override
  String limit_crop_min(String crop) {
    return '$crop: رقبہ آپ کی کم سے کم حد پر رکھا گیا ہے۔';
  }

  @override
  String shadow_land(String amount) {
    return 'ایک اور ایکڑ سے تقریباً $amount مزید مل سکتے ہیں۔';
  }

  @override
  String shadow_capital(String amount) {
    return 'ہر اضافی 1,000 روپے سے تقریباً $amount مزید مل سکتے ہیں۔';
  }

  @override
  String shadow_water(String amount) {
    return 'ایک اور ایکڑ انچ پانی سے تقریباً $amount مزید مل سکتے ہیں۔';
  }

  @override
  String get nothingLimits =>
      'اس منصوبے پر کوئی حد نہیں۔ مزید زمین، رقم یا پانی سے منافع نہیں بڑھے گا۔';

  @override
  String idleLand(String area) {
    return '$area خالی رہے گا';
  }

  @override
  String usedOf(String used, String limit) {
    return '$limit میں سے $used استعمال';
  }

  @override
  String get money => 'رقم';

  @override
  String get water => 'پانی';

  @override
  String get land => 'زمین';

  @override
  String get savePlan => 'منصوبہ محفوظ کریں';

  @override
  String get planSaved => 'منصوبہ محفوظ ہو گیا';

  @override
  String get infeasible => 'ان حدود میں کوئی منصوبہ ممکن نہیں';

  @override
  String get nothingToPlant =>
      'کاشت سے نقصان ہوگا یا بجٹ نہیں، اس لیے کچھ نہیں لگایا گیا۔';

  @override
  String get assumptions => 'اس میں کیا فرض کیا گیا ہے';

  @override
  String get sellTitle => 'پیداوار بیچیں';

  @override
  String get crop => 'فصل';

  @override
  String get quantityMaunds => 'مقدار (من)';

  @override
  String get preset_balanced => 'متوازن';

  @override
  String get preset_fastest => 'تیز ترین';

  @override
  String get preset_cheapest => 'سستا ترین';

  @override
  String get preset_gentlest => 'ہموار سڑک';

  @override
  String get preset_freshest => 'تازہ ترین';

  @override
  String get advanced => 'باریک ترتیب';

  @override
  String get weightDistance => 'فاصلہ اہم ہے';

  @override
  String get weightTime => 'وقت اہم ہے';

  @override
  String get weightRough => 'ہموار سڑک اہم ہے';

  @override
  String get weightSpoil => 'تازگی اہم ہے';

  @override
  String get findMarkets => 'بہترین منڈیاں تلاش کریں';

  @override
  String get topMarkets => 'آپ کے لیے بہترین منڈیاں';

  @override
  String get netIncome => 'آپ کی بچت';

  @override
  String pricePerMaund(String price) {
    return '$price فی من';
  }

  @override
  String priceAsOf(String date) {
    return '$date کا بھاؤ';
  }

  @override
  String get saleValue => 'فروخت کی قیمت';

  @override
  String get transportCost => 'کرایہ';

  @override
  String get spoilage => 'خرابی کا نقصان';

  @override
  String get distance => 'فاصلہ';

  @override
  String km(String km) {
    return '$km کلومیٹر';
  }

  @override
  String get travelTime => 'سفر کا وقت';

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours گھنٹے $minutes منٹ';
  }

  @override
  String get arrival => 'پہنچنے کا اندازہ';

  @override
  String get valueLost => 'قیمت میں کمی';

  @override
  String get showOptions => 'راستوں کا موازنہ کریں';

  @override
  String get routeOptions => 'راستوں کے انتخاب';

  @override
  String get tag_fastest => 'تیز ترین';

  @override
  String get tag_shortest => 'مختصر ترین';

  @override
  String get tag_gentlest => 'ہموار ترین';

  @override
  String get tag_freshest => 'تازہ ترین';

  @override
  String get otherRoute => 'درمیانی انتخاب';

  @override
  String get mandiLocationNote => 'کچھ منڈیوں کی جگہ اندازاً (شہر کا مرکز) ہے۔';

  @override
  String get marketTitle => 'منڈی کے بھاؤ';

  @override
  String get market => 'منڈی';

  @override
  String get allMandis => 'تمام منڈیاں';

  @override
  String get latestPrices => 'تازہ ترین بھاؤ (فی من)';

  @override
  String get noPrices => 'اس فصل کا ابھی کوئی بھاؤ نہیں۔';

  @override
  String priceChartTitle(String mandi) {
    return 'فی من بھاؤ: $mandi';
  }

  @override
  String get noData => 'ابھی دکھانے کو کچھ نہیں۔';

  @override
  String get mandiTitle => 'ڈیجیٹل منڈی';

  @override
  String get mandiTeaser =>
      'اپنی فصل پیش کریں اور خریداروں کو بولی لگانے دیں۔ مشق: کوئی رقم منتقل نہیں ہوتی۔';

  @override
  String get mandiPractice =>
      'مشق کے لیے: کوئی رقم نہ رکھی جاتی ہے نہ بھیجی جاتی ہے، اور یہاں کا سودا قانونی طور پر لازم نہیں۔';

  @override
  String get mandiOpen => 'کھلی بولیاں';

  @override
  String get mandiSelling => 'میری فصلیں';

  @override
  String get mandiBidding => 'میری بولیاں';

  @override
  String get mandiDeals => 'میرے سودے';

  @override
  String get mandiSellLot => 'فصل بیچیں';

  @override
  String get mandiEmpty => 'ابھی یہاں کچھ نہیں۔';

  @override
  String get mandiNoDeals =>
      'ابھی کوئی سودا نہیں۔ بولی جیتنے پر سودا یہاں نظر آئے گا۔';

  @override
  String get mandiListing => 'فصل کی بولی';

  @override
  String mandiMaunds(String amount) {
    return '$amount من';
  }

  @override
  String mandiReserve(String price) {
    return 'کم از کم قیمت $price فی من';
  }

  @override
  String mandiBestBid(String price) {
    return 'سب سے اونچی بولی $price فی من';
  }

  @override
  String get mandiNoBids => 'ابھی کوئی بولی نہیں';

  @override
  String mandiEnds(String time) {
    return '$time پر ختم';
  }

  @override
  String get mandiYourBid => 'آپ کی بولی';

  @override
  String get mandiPriceField => 'فی من قیمت (روپے)';

  @override
  String mandiMinimum(String price) {
    return 'کم از کم $price';
  }

  @override
  String get mandiPlaceBid => 'بولی لگائیں';

  @override
  String mandiConfirmBid(String price) {
    return 'فی من $price کی بولی لگائیں؟';
  }

  @override
  String get mandiAccept => 'سب سے اونچی بولی قبول کریں';

  @override
  String mandiConfirmAccept(String price) {
    return 'فی من $price پر بیچیں؟ یہ واپس نہیں ہو سکتا۔';
  }

  @override
  String get mandiWithdraw => 'فہرست واپس لیں';

  @override
  String mandiConfirmStep(String step) {
    return '$step؟';
  }

  @override
  String get mandiSeeDeals => 'اس فصل کا سودا ہو گیا ہے: ”میرے سودے“ دیکھیں۔';

  @override
  String mandiBids(String count) {
    return 'بولیاں ($count)';
  }

  @override
  String get mandiYou => 'آپ';

  @override
  String mandiYouBuy(String name) {
    return 'آپ $name سے خرید رہے ہیں';
  }

  @override
  String mandiYouSell(String name) {
    return 'آپ $name کو بیچ رہے ہیں';
  }

  @override
  String get mandiReserveField => 'کم از کم فی من قیمت (روپے)';

  @override
  String get mandiDistrict => 'ضلع';

  @override
  String get mandiDuration => 'بولی کب تک کھلی رہے';

  @override
  String mandiDays(String count) {
    return '$count دن';
  }

  @override
  String get mandiNote => 'خریداروں کے لیے نوٹ (اختیاری)';

  @override
  String get mandiPublish => 'فصل پیش کریں';

  @override
  String get lot_open => 'کھلی';

  @override
  String get lot_awarded => 'بک گئی';

  @override
  String get lot_expired => 'بغیر بولی کے ختم';

  @override
  String get lot_cancelled => 'واپس لی گئی';

  @override
  String get deal_awaiting_payment => 'خریدار کی ادائیگی کا انتظار';

  @override
  String get deal_funded => 'ادائیگی درج ہو گئی؛ مال پہنچنے کا انتظار';

  @override
  String get deal_delivered => 'مال بھیجا گیا؛ خریدار کی تصدیق باقی';

  @override
  String get deal_released => 'سودا مکمل';

  @override
  String get deal_disputed => 'تنازع';

  @override
  String get deal_refunded => 'رقم واپس';

  @override
  String get deal_cancelled => 'منسوخ';

  @override
  String get act_fund => 'ادائیگی درج کریں';

  @override
  String get act_cancel => 'سودا منسوخ کریں';

  @override
  String get act_deliver => 'مال بھیج دیا';

  @override
  String get act_confirm => 'مال مل گیا';

  @override
  String get act_dispute => 'مسئلہ درج کریں';

  @override
  String get act_release => 'رقم بیچنے والے کو دیں';

  @override
  String get act_refund => 'خریدار کو رقم واپس کریں';

  @override
  String get homeHeroLine => 'آج آپ کیا کرنا چاہیں گے؟';

  @override
  String get welcomeKicker => 'مٹی سے منڈی تک، ایک ایپ میں';

  @override
  String get quickSoil => 'مٹی';
}

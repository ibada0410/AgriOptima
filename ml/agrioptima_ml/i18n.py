"""User-facing server messages in English and Urdu.

The language is a context variable: the API sets it per request from `Accept-Language`;
the command-line pipeline never sets it, so artifacts stay in English and deterministic.
The Urdu text was written for this project; the project owner checked it on 2026-11-29. Check text
added or changed after that date again (docs/URDU_REVIEW.md lists every message side by side).
"""
from __future__ import annotations

from contextvars import ContextVar

from . import config as C

LANGUAGES = ("en", "ur")
LANG: ContextVar[str] = ContextVar("agrioptima_lang", default="en")

# key -> (English, Urdu). Placeholders in braces must match between the two.
MESSAGES: dict[str, tuple[str, str]] = {
    # ---- yield forecasts ----
    "yield.climate_observed": ("observed {year} season for {district}",
                               "{district} کا {year} کے موسم کا ریکارڈ"),
    "yield.climate_average": ("average of {n} seasons ({first}-{last}) for {district}",
                              "{district} کے {n} موسموں ({first}-{last}) کا اوسط"),
    "yield.climate_latest": ("latest observed season ({year}) for {district}",
                             "{district} کا تازہ ترین موسم ({year})"),
    "yield.climate_overrides": ("{text}; your values used for {names}",
                                "{text}؛ {names} کے لیے آپ کے اعداد استعمال ہوئے"),
    "yield.lags": ("{district} yield history up to {year}", "{district} کی {year} تک کی پیداوار"),
    "yield.soil_point": ("kriging at the selected point", "منتخب جگہ کی مٹی کا اندازہ"),
    "yield.soil_district": ("kriging at the {district} district centroid",
                            "{district} ضلع کے درمیان کی مٹی کا اندازہ"),
    "yield.stale": ("The newest yield on record is from {latest}; it stands in for {previous}.",
                    "پیداوار کا تازہ ترین ریکارڈ {latest} کا ہے؛ اسے {previous} کی جگہ استعمال کیا گیا ہے۔"),
    "yield.soil_outside": ("Outside the soil sampling area: soil inputs are extrapolated.",
                           "جگہ مٹی کے نمونوں والے علاقے سے باہر ہے، اس لیے مٹی کے اعداد صرف اندازہ ہیں۔"),
    "yield.weaker_than_last_year": (
        "{crop}: in testing, this forecast was less accurate than simply using last year's yield. "
        "Treat it only as a rough guide.",
        "{crop}: آزمائش میں یہ اندازہ صرف پچھلے سال کی پیداوار لینے سے بھی کم درست رہا۔ "
        "اسے صرف موٹا اندازہ سمجھیں۔"),
    "yield.narrow_range": (
        "{crop}: in testing, the real yield fell between the low and high figures only {percent}% of the "
        "time (aim: {target}%). It can easily be outside this range.",
        "{crop}: آزمائش میں اصل پیداوار صرف {percent}% بار کم اور زیادہ والے اعداد کے درمیان رہی "
        "(ہدف: {target}%)۔ پیداوار اس حد سے باہر بھی آسانی سے ہو سکتی ہے۔"),
    "yield.interval": ("calibrated {percent}% band (low to high)",
                       "کم سے زیادہ تک کی حد (ہدف {percent}%)"),
    "yield.driver_raised": ("{factor} raised yield by {amount} t/ha",
                            "{factor} نے پیداوار {amount} ٹن فی ہیکٹر بڑھائی"),
    "yield.driver_lowered": ("{factor} lowered yield by {amount} t/ha",
                             "{factor} نے پیداوار {amount} ٹن فی ہیکٹر گھٹائی"),
    "yield.suitability_definition": (
        "Average predicted median yield over the recent test seasons divided by the crop's average "
        "training yield. 1.00 is typical; higher means the crop does relatively well here.",
        "حالیہ موسموں کی اندازاً درمیانی پیداوار کو فصل کی اوسط پیداوار پر تقسیم کیا گیا ہے۔ "
        "1.00 عام سطح ہے؛ زیادہ کا مطلب ہے کہ یہاں فصل نسبتاً اچھی رہتی ہے۔"),
    "yield.unknown_district": ("Unknown district '{district}'. Supported: {supported}.",
                               "ضلع '{district}' معلوم نہیں۔ دستیاب اضلاع: {supported}۔"),
    "yield.not_enough_history": ("Not enough yield history for {crop} in {district} before {year}.",
                                 "{district} میں {year} سے پہلے {crop} کی پیداوار کا کافی ریکارڈ نہیں۔"),
    "yield.no_history": ("No yield history for {crop} in {district}.",
                         "{district} میں {crop} کی پیداوار کا کوئی ریکارڈ نہیں۔"),
    "yield.no_history_anywhere": ("No yield history for {crop} in any district.",
                                  "{crop} کی پیداوار کا کسی ضلع میں ریکارڈ نہیں۔"),
    "yield.no_recent": ("No recent seasons for {crop} in {district}.",
                        "{district} میں {crop} کے حالیہ موسموں کا ریکارڈ نہیں۔"),
    "yield.no_crop_assessed": ("No crop could be assessed for this location.",
                               "اس جگہ کے لیے کسی فصل کا اندازہ نہیں لگ سکا۔"),
    # ---- soil ----
    "soil.ph.acidic": ("Acidic. This is unusual for Punjab; consider a soil test.",
                       "تیزابی۔ پنجاب میں غیر معمولی؛ مٹی کا ٹیسٹ کروائیں۔"),
    "soil.ph.neutral": ("Neutral, which suits most crops.", "معتدل۔ زیادہ تر فصلوں کے لیے اچھی۔"),
    "soil.ph.slightly_alkaline": ("Slightly alkaline, which is common in Punjab.",
                                  "ہلکی کلراٹھی (الکلائن)، پنجاب میں عام ہے۔"),
    "soil.ph.strongly_alkaline": (
        "Strongly alkaline. Some crops may struggle; ask about gypsum.",
        "زیادہ کلراٹھی۔ کچھ فصلوں کو مشکل ہو سکتی ہے؛ جپسم کے بارے میں پوچھیں۔"),
    "soil.nitrogen_pct.low": ("Low nitrogen. The crop will likely need fertiliser.",
                              "نائٹروجن کم ہے۔ فصل کو کھاد کی ضرورت ہوگی۔"),
    "soil.nitrogen_pct.medium": ("Moderate nitrogen.", "نائٹروجن درمیانی ہے۔"),
    "soil.nitrogen_pct.high": ("Good nitrogen level.", "نائٹروجن اچھی ہے۔"),
    "soil.moisture_pct.dry": ("Dry soil. Plan irrigation early.", "مٹی خشک ہے۔ آبپاشی کا بندوبست جلد کریں۔"),
    "soil.moisture_pct.moderate": ("Moderate soil moisture.", "نمی درمیانی ہے۔"),
    "soil.moisture_pct.moist": ("Moist soil. Watch for waterlogging.", "مٹی نم ہے۔ پانی کھڑا نہ ہونے دیں۔"),
    "soil.outside": ("Outside the sampled area: these soil values are extrapolated and less reliable.",
                     "نمونوں والے علاقے سے باہر: مٹی کے یہ اعداد اندازہ ہیں اور کم قابلِ اعتبار ہیں۔"),
    "soil.too_far": ("This point is {km} km from the nearest supported district. "
                     "AgriOptima currently covers Punjab only.",
                     "یہ جگہ قریب ترین ضلع سے {km} کلومیٹر دور ہے۔ ایگری آپٹیما فی الحال صرف پنجاب کے لیے ہے۔"),
    # ---- planting plan ----
    "plan.cost": (
        "Cost per acre is the Punjab Crop Reporting Service average for {year}, without land rent. "
        "Add your rent if you lease the land; today's input prices may differ.",
        "فی ایکڑ خرچ پنجاب کراپ رپورٹنگ سروس کا {year} کا اوسط ہے، زمین کا ٹھیکہ شامل نہیں۔ "
        "ٹھیکے کی زمین ہو تو ٹھیکہ الگ جمع کریں؛ آج کے نرخ مختلف ہو سکتے ہیں۔"),
    "plan.water": (
        "Water use is the FAO indicative crop water need; canal losses and rice flooding are not included.",
        "پانی کی ضرورت ایف اے او کا عمومی اندازہ ہے؛ نہر کا ضیاع اور دھان میں کھڑا پانی شامل نہیں۔"),
    "plan.prices": (
        "Grain prices are the latest mandi averages (an official reference price where there is none). "
        "Potato and tomato use the official price of the same cost sheet, because their mandi price changes "
        "a lot before harvest.",
        "اناج کے بھاؤ تازہ ترین منڈی ریٹ کا اوسط ہیں (جہاں ریٹ نہ ہو وہاں سرکاری حوالہ قیمت)۔ آلو اور ٹماٹر "
        "کے لیے اسی سرکاری لاگت شیٹ کی قیمت لی گئی ہے، کیونکہ کٹائی تک ان کا منڈی بھاؤ بہت بدل جاتا ہے۔"),
    "plan.bands": (
        "Profit bands add each crop's low or high yield, as if all crops had a bad or good year together.",
        "خراب اور اچھے سال کا منافع یہ مان کر جوڑا گیا ہے کہ سب فصلوں کا سال ایک ساتھ خراب یا اچھا رہے۔"),
    "plan.vegetables_assumed": ("Potato and tomato yields are ASSUMED ranges; no yield records are loaded.",
                                "آلو اور ٹماٹر کی پیداوار فرضی ہے؛ پیداوار کا کوئی ریکارڈ موجود نہیں۔"),
    "plan.vegetables_records": (
        "Potato and tomato yields come from official district records (2022-25), not from a forecast model.",
        "آلو اور ٹماٹر کی پیداوار سرکاری ضلعی ریکارڈ (2022-25) سے لی گئی ہے، ماڈل کے اندازے سے نہیں۔"),
    "plan.no_crop": ("No crop can be planned for this season and place.",
                     "اس موسم اور جگہ کے لیے کسی فصل کا منصوبہ نہیں بن سکتا۔"),
    "plan.one_crop": ("Only one crop is available this season, so the diversity limit was not applied.",
                      "اس موسم میں صرف ایک فصل دستیاب ہے، اس لیے ایک فصل کی حد لاگو نہیں کی گئی۔"),
    "plan.unplanted": ("{acres} acres are left unplanted under these limits.",
                       "ان حدود میں {acres} ایکڑ خالی رہیں گے۔"),
    "plan.min_above_allowed": (
        "The minimum for {crop} ({minimum} acres) is above what is allowed ({allowed} acres) by the "
        "land, diversity or maximum limits.",
        "{crop} کی کم از کم حد ({minimum} ایکڑ) زمین، ایک فصل کی حد یا زیادہ سے زیادہ حد کی اجازت "
        "({allowed} ایکڑ) سے زیادہ ہے۔"),
    "plan.need_land": ("{need} acres of land (you have {have})", "{need} ایکڑ زمین (آپ کے پاس {have})"),
    "plan.need_capital": ("{need} PKR of capital (you have {have})", "{need} روپے (آپ کے پاس {have})"),
    "plan.need_water": ("{need} m³ of water (you have {have})",
                        "{need} مکعب میٹر پانی (آپ کے پاس {have})"),
    "plan.min_need": ("Your minimum crop areas need {items}.", "آپ کے کم از کم رقبے کے لیے چاہیے: {items}۔"),
    "plan.and": (" and ", " اور "),
    "plan.no_solution": ("No plan satisfies all the limits together.",
                         "کوئی منصوبہ تمام حدود ایک ساتھ پوری نہیں کرتا۔"),
    "plan.no_option": ("No crop is available for this season.", "اس موسم کے لیے کوئی فصل دستیاب نہیں۔"),
    "plan.negative": ("{name} must be a non-negative number.", "{name} صفر یا اس سے بڑا عدد ہو۔"),
    "plan.acres_zero": ("total_acres must be greater than zero.", "کل رقبہ صفر سے زیادہ ہو۔"),
    "plan.risk": ("risk_aversion must be between 0 and 1.", "احتیاط کی سطح 0 اور 1 کے درمیان ہو۔"),
    "plan.share": ("max_crop_share must be in (0, 1].", "ایک فصل کا حصہ 0 سے زیادہ اور 1 تک ہو۔"),
    "plan.step": ("acre_step must be positive.", "ایکڑ کا قدم صفر سے زیادہ ہو۔"),
    "plan.duplicate": ("Duplicate crop options.", "ایک فصل دو بار دی گئی ہے۔"),
    "plan.minmax_negative": ("{crop}: min/max acres must be non-negative.",
                             "{crop}: کم از کم اور زیادہ سے زیادہ رقبہ منفی نہیں ہو سکتا۔"),
    "plan.min_over_max": ("{crop}: minimum acres is larger than maximum acres.",
                          "{crop}: کم از کم رقبہ زیادہ سے زیادہ رقبے سے بڑا ہے۔"),
    "plan.bad_season": ("season must be one of {seasons}", "موسم ان میں سے ایک ہو: {seasons}"),
    "plan.wrong_season": ("{crops} cannot be planted in the {season} season with these settings.",
                          "ان ترتیبات کے ساتھ {season} میں {crops} کی کاشت نہیں ہو سکتی۔"),
    # ---- routing and markets ----
    "route.assumed": (
        "Spoilage rates, transport costs, truck size and road speeds are assumptions; road roughness is "
        "estimated from map tags and road type.",
        "خرابی کی شرح، کرایہ، گاڑی کا سائز اور رفتار فرضی اندازے ہیں؛ سڑک کی ناہمواری نقشے کی معلومات "
        "اور سڑک کی قسم سے لگایا گیا اندازہ ہے۔"),
    "route.locations": ("Some market locations are approximate (town centre).",
                        "کچھ منڈیوں کی جگہ اندازاً (شہر کا مرکز) ہے۔"),
    "route.one_temperature": (
        "One temperature (typical for the departure month and hour) is used for the whole trip.",
        "پورے سفر کے لیے ایک ہی درجہ حرارت لیا گیا ہے (روانگی کے مہینے اور وقت کے مطابق)۔"),
    "route.stale": ("Some prices are more than 30 days old (crop may be out of season).",
                    "کچھ بھاؤ 30 دن سے پرانے ہیں (ہو سکتا ہے فصل کا موسم نہ ہو)۔"),
    "route.hardly_spoils": ("This crop hardly spoils in transit, so price and distance decide the ranking.",
                            "یہ فصل راستے میں بہت کم خراب ہوتی ہے، اس لیے ترتیب بھاؤ اور فاصلے سے طے ہوتی ہے۔"),
    "route.weights_negative": ("Weights must be finite and non-negative.", "وزن منفی نہیں ہو سکتے۔"),
    "route.weights_zero": ("At least one weight must be positive.", "کم از کم ایک وزن صفر سے زیادہ ہو۔"),
    "route.unknown_crop": ("Unknown crop '{crop}'. Choose from {choices}.",
                           "فصل '{crop}' معلوم نہیں۔ ان میں سے چنیں: {choices}۔"),
    "route.origin_far": ("The origin is {km} km from the nearest mapped road (outside coverage).",
                         "آپ کی جگہ قریب ترین سڑک سے {km} کلومیٹر دور ہے (علاقے سے باہر)۔"),
    "route.destination_far": ("The destination is {km} km from the nearest mapped road (outside coverage).",
                              "منزل قریب ترین سڑک سے {km} کلومیٹر دور ہے (علاقے سے باہر)۔"),
    "route.algorithm": ("algorithm must be dijkstra, astar or pareto",
                        "طریقہ dijkstra، astar یا pareto ہو"),
    "route.no_path": ("No road path connects these two places.", "ان دو جگہوں کے درمیان کوئی سڑک نہیں ملی۔"),
    "route.sugarcane": ("Sugarcane is sold to sugar mills, so there are no mandi prices for it.",
                        "گنا شوگر ملوں کو بیچا جاتا ہے، اس لیے اس کا منڈی ریٹ نہیں ہوتا۔"),
    "route.no_price": ("No mandi with a price for {crop} on or before {date}.",
                       "{date} تک {crop} کا بھاؤ کسی منڈی میں موجود نہیں۔"),
    "route.unreachable": ("No mandi is reachable from this location.",
                          "اس جگہ سے کسی منڈی تک راستہ نہیں ملا۔"),
    "market.no_mandi": ("Mandi '{name}' not found.", "منڈی '{name}' نہیں ملی۔"),
    "market.unknown_crop": ("Unknown crop '{crop}'. Choose from {choices}.",
                            "فصل '{crop}' معلوم نہیں۔ ان میں سے چنیں: {choices}۔"),
    # ---- digital mandi ----
    "auction.not_found": ("Listing not found.", "یہ فہرست نہیں ملی۔"),
    "auction.closed": ("This listing is closed.", "یہ بولی بند ہو چکی ہے۔"),
    "auction.own_listing": ("You cannot bid on your own listing.", "اپنی فصل پر خود بولی نہیں لگا سکتے۔"),
    "auction.bid_too_low": ("Your bid for {crop} must be at least Rs {minimum} per maund.",
                            "{crop} کے لیے آپ کی بولی کم از کم {minimum} روپے فی من ہو۔"),
    "auction.no_bids": ("There are no bids to accept yet.", "ابھی قبول کرنے کے لیے کوئی بولی نہیں۔"),
    "auction.has_bids": ("A listing with bids cannot be cancelled.",
                         "جس فہرست پر بولی لگ چکی ہو وہ منسوخ نہیں ہو سکتی۔"),
    "auction.not_seller": ("Only the seller can do this.", "یہ کام صرف بیچنے والا کر سکتا ہے۔"),
    "auction.too_many": ("You already have {limit} open listings.", "آپ کی {limit} فہرستیں پہلے سے کھلی ہیں۔"),
    "escrow.not_found": ("Deal not found.", "سودا نہیں ملا۔"),
    "escrow.wrong_state": ("That step is not possible at this stage of the deal.",
                           "سودے کے اس مرحلے پر یہ قدم ممکن نہیں۔"),
    "escrow.not_your_turn": ("Only the other side can do that step.", "یہ قدم صرف دوسرا فریق اٹھا سکتا ہے۔"),
    "escrow.notice": ("Practice only: no money is held or moved.",
                      "صرف مشق کے لیے: کوئی رقم نہ رکھی جاتی ہے نہ بھیجی جاتی ہے۔"),
    # ---- accounts, saved items and general ----
    "auth.login_required": ("Please log in.", "براہ کرم لاگ اِن کریں۔"),
    "auth.account_gone": ("This account no longer exists.", "یہ اکاؤنٹ اب موجود نہیں۔"),
    "auth.username_taken": ("That username is already taken.", "یہ صارف نام پہلے سے استعمال میں ہے۔"),
    "auth.bad_credentials": ("Wrong username or password.", "صارف نام یا پاس ورڈ غلط ہے۔"),
    "auth.session_expired": ("Your session is invalid or has expired. Please log in again.",
                             "آپ کا سیشن ختم ہو گیا ہے۔ براہ کرم دوبارہ لاگ اِن کریں۔"),
    "farm.not_found": ("Farm not found.", "کھیت نہیں ملا۔"),
    "plan.not_found": ("Plan not found.", "منصوبہ نہیں ملا۔"),
    "input.district_or_point": ("Give either ?district= or both ?lat= and ?lon=.",
                                "ضلع یا نقشے کی جگہ (lat اور lon) دیں۔"),
    "input.invalid": ("Check these values: {fields}", "ان معلومات کو دوبارہ دیکھیں: {fields}"),
    "general.rate_limited": ("Too many requests. Please wait a moment.",
                             "بہت زیادہ درخواستیں۔ تھوڑا انتظار کریں۔"),
    "general.not_found": ("Not Found", "یہ چیز نہیں ملی۔"),
    "general.method_not_allowed": ("Method Not Allowed", "یہ طریقہ اجازت یافتہ نہیں۔"),
    "general.not_ready": (
        "'{name}' is not available. Run `make train` (or `python -m agrioptima_ml.pipeline --all`) "
        "and restart the API.",
        "'{name}' دستیاب نہیں۔ سرور پر ماڈل تیار کر کے اسے دوبارہ چلائیں۔"),
}


def language() -> str:
    return LANG.get()


def parse_accept_language(header: str | None) -> str:
    """'ur' when Urdu is the first preference, otherwise English."""
    first = (header or "").split(",")[0].split(";")[0].strip().lower()
    return "ur" if first == "ur" or first.startswith("ur-") else "en"


def tr(key: str, **params) -> str:
    english, urdu = MESSAGES[key]
    return (urdu if LANG.get() == "ur" else english).format(**params)


def crop_name(crop: str) -> str:
    """English keeps the API key ('wheat'); Urdu uses the Urdu crop name."""
    if LANG.get() == "ur" and crop in C.CROP_LABELS:
        return C.CROP_LABELS[crop]["ur"]
    return crop


def crop_heading(crop: str) -> str:
    """The crop name where it starts a sentence."""
    name = crop_name(crop)
    return name[:1].upper() + name[1:]


def district_name(district: str) -> str:
    return C.DISTRICT_LABELS_UR.get(district, district) if LANG.get() == "ur" else district


def season_name(season: str) -> str:
    return {"rabi": "ربیع", "kharif": "خریف"}.get(season, season) if LANG.get() == "ur" else season


def join(items: list[str]) -> str:
    return ("، " if LANG.get() == "ur" else ", ").join(items)


def feature_label(feature: str) -> str:
    meta = C.FEATURE_LABELS.get(feature, {"label": feature})
    return FEATURE_LABELS_UR.get(feature, meta["label"]) if LANG.get() == "ur" else meta["label"]


FEATURE_LABELS_UR = {
    "tmean": "موسم کا درجہ حرارت", "tmax": "دن کی گرمی", "tmin": "رات کا درجہ حرارت",
    "dtr": "دن اور رات کا فرق", "rain_total": "موسم کی بارش", "rain_days": "بارش والے دن",
    "solar": "دھوپ", "hot_days35": "35 ڈگری سے گرم دن", "hot_days40": "40 ڈگری سے گرم دن",
    "tmax_late": "آخری دنوں کی گرمی", "rain_late": "آخری دنوں کی بارش",
    "tmin_early": "ابتدائی راتوں کا درجہ حرارت", "ph": "مٹی کی پی ایچ", "nitrogen_pct": "مٹی کی نائٹروجن",
    "moisture_pct": "مٹی کی نمی", "lag1": "پچھلے سال کی پیداوار", "lag3_mean": "پچھلے تین سال کی پیداوار",
}

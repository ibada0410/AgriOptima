# Decisions, data sources, assumptions and bug fixes

## 1. Inputs as received

* The files arrived flat in one folder with ` (1)` suffixes. They were copied, byte for byte, to
  `notebooks/` and `data/` under their intended names. The originals are untouched.
* **`weather_daily.csv.gz` was not supplied.** `scripts/reconstruct_weather.py` regenerates the synthetic
  one with notebook 00's generator (seed 42). It reproduces the supplied `season_features.csv` to machine
  precision (largest difference 2.3e-13).
* All supplied and generated synthetic inputs are kept in `data/synthetic/`. The tests use them, so test
  behaviour does not depend on which real files are in `data/raw/`.

## 2. Bugs found and fixed

| # | Where | Problem | Fix |
|---|---|---|---|
| 1 | notebook 00 | The synthetic flag of cached weather was read from `df.attrs`, which does not survive CSV | flag stored as an `is_synthetic` column |
| 2 | notebook 00 | `processed/weather_daily.csv.gz` had no flag, so copying it to `raw/` would present synthetic weather as real | flag column written |
| 3 | notebooks 00, 02 | `astype(bool)` turns the strings `"False"` or blank cells into `True`/unpredictable values | strict `parse_flag`; unrecognised counts as synthetic |
| 4 | notebook 02 | Lags used the previous *row*; with a gap in real yields an older year became "last year" | lags aligned on calendar year |
| 5 | notebook 02 | An unreadable flag became the string `"unknown"` | treated as synthetic |
| 6 | notebook 00 | Duplicate or non-positive yields were accepted | duplicates raise; non-positive rows dropped with a warning |
| 7 | notebook 01 | Repeated soil sample coordinates make the kriging system singular | repeated locations averaged |
| 8 | notebook 00 | Years fixed at 2003-2022 | end year extends to the newest data |
| 9 | road graph | The OSM `surface` tag was never read (OSMnx does not keep it by default), so unpaved roads were not rough | `surface`, `smoothness`, `maxspeed:hgv` requested and used |
| 10 | docker-compose | On a first run PostgreSQL reported healthy while listening only on its local socket, so the API crashed | health check uses TCP (`-h 127.0.0.1`) |
| 11 | Docker image | XGBoost pulled a 336 MB NVIDIA library that a CPU server never uses | `xgboost-cpu` (same release) on Linux |
| 12 | soil map | The yield layer failed for the whole map when one district had no record for the crop | such districts are skipped |
| 13 | market ranking | A market could win with a price many months old | quotes older than 35 days than the newest are ignored |
| 14 | auction (new) | An account without a display name would show its username, possibly a phone number | shown as `#id` (found by its test) |
| 15 | app | Server sentences were forced left-to-right; crop drop-downs overflowed on small Urdu screens; the plan said both money and water "run out first" | direction follows the language; drop-downs ellipsise; wording fixed |
| 16 | app, GPS | On first use Android shows Google's "location accuracy" consent; if the user declined or took too long the app said it could not find the location | falls back to the phone's own GPS (found on the emulator) |
| 17 | app, prices | With a single day of prices the chart repeated one month label four times | one centred date; day and month for short histories |
| 18 | Android build | Gradle was allowed 8 GB, starving a 16 GB computer that also runs Docker and an emulator | 3 GB |

## 3. ML methodology and determinism

* Time split (train ≤ 2015, validation 2016-18, test 2019+), selection on validation only, a single test
  evaluation, baselines, conformal calibration and LOO-CV are as in the notebooks. With
  `AGRIOPTIMA_NOTEBOOK_MODE=1` on the synthetic data every metric matches the notebook run with difference 0.0 (`ml/artifacts/notebook_comparison.json`,
  produced on the synthetic files).
* History starts in 2003 (`config.START_YEAR`), as in the notebooks, although real yields go back further (Basmati rice to 1985, other crops to 1990-91).
  It was deliberately **not** changed after seeing test results on real data. Using the longer history is a
  fair experiment only if it is judged on the validation years.
* XGBoost depends on its thread count and is pinned to 8 (`config.XGB_THREADS`). LightGBM runs
  deterministic and single-threaded. The lag mean uses the notebook's `rolling(3)` arithmetic.
* SHAP: `TreeExplainer` for tree models; exact linear SHAP for ridge.
* Across platforms (Windows / Python 3.12 against the Linux / 3.11 container, real data) ridge, LightGBM and
  the band coverage are identical, and the same models are chosen; **XGBoost differs slightly** (for
  example wheat test R² 0.05 against -0.01). Quote the figures of the machine that trained the served files.

### Results on real data (read this before quoting accuracy)

Test seasons 2019 onwards; numbers in `ml/artifacts/metrics_yield.json`.

| Crop | Chosen on validation | Test R² | Typical miss | Last-year baseline (R², miss) | Real yield inside the 80 % band |
|---|---|---|---|---|---|
| wheat | average of the last 3 years | 0.78 | 6.8 % | **0.80**, 6.4 % | 70 % |
| rice | last year's yield | 0.41 | 7.9 % | 0.41, 7.9 % (same method) | 74 % |
| cotton | average of the last 3 years | **0.33** | **21.9 %** | -0.10, 27.3 % | 52 % |
| maize | ridge | **0.35** | **18.0 %** | 0.29, 18.8 % | 62 % |
| sugarcane | last year's yield | 0.50 | 8.8 % | 0.50, 8.8 % (same method) | 70 % |

* The target of R² 0.82 is **still not met by any crop** (wheat is closest), and no band reaches 80 %.
* Wheat's 3-year average is slightly less accurate than last year's yield on the test years, so the app
  still warns on wheat; the bands still warn where coverage is below 80 %.

### Forecast upgrade (2026-11-30), and what it means for the test figures

The first real-data run (notebook method) gave test R² wheat 0.05, rice 0.01, cotton 0.25, maize 0.35,
sugarcane 0.00, and bands holding the real yield 38-68 % of the time. Two changes followed:

1. **The history forecasts are candidates.** "Same as last year" and "average of the last three years" now
   compete with ridge, XGBoost and LightGBM, and the winner is still chosen **on the validation years
   only**. On those years they beat every ML model for wheat, rice, cotton and sugarcane; ridge stays best
   for maize. Rationale: with district data the yield level is mostly carried by recent history, and the
   tree models cannot follow the upward trend.
2. **The band is a relative conformal band around the chosen forecast**: forecast × (1 ± q), q = the
   conformal 80 % level of |actual − forecast| / forecast on the validation years (model refitted on the
   training years only). The LightGBM quantile models were missing the trend.

**Honesty note:** these changes were made **after** the test results of the first run had been seen, so
the new test figures are no longer a fully independent, single look at unseen data. The selection rule
itself never looks at the test years, but the decision to widen the candidate set was prompted by them.
Treat the improvement as indicative until it is confirmed on seasons not yet published (2026 onwards).
`AGRIOPTIMA_NOTEBOOK_MODE=1` restores the notebook's candidates and band (used for the notebook
comparison on synthetic data).

* Soil inputs are still synthetic (section 4), so soil features only act as district labels.

## 4. Data in `data/raw/` and where it comes from

| File | Source | Real? |
|---|---|---|
| `yields.csv` | Punjab Crop Reporting Service district estimates, 1985-2025 (Basmati rice from 1985, others from 1990-91) | real |
| `vegetable_yields.csv` | same service, potato and tomato 2022-25 | real |
| `weather_daily.csv.gz` | NASA POWER daily data at the 14 district centres, 2002-2025 | real (satellite/model product) |
| `mandi_prices.csv` | AMIS Punjab wholesale prices (556 rows, 2025-06 to 2026-11) | real |
| `mandis.csv` | AMIS market towns; locations from OpenStreetMap | real names; 40 of 50 locations are town centres |
| `soil_points.csv` | generated | **synthetic** |

### District yields (`scripts/import_crs_yields.py`)

* Source: https://agripunjab.gov.pk/crs-crop-estimates; the exact PDFs are in `data/external/crs/`.
* **The published "maund" changes inside the series**: 37.3242 kg up to fiscal year 2019-20, 40 kg from
  2020-21. This was found by checking area × yield against production, and the importer repeats that check
  for every year and stops if it fails. Using 40 kg throughout would have inflated 1990-2019 by 7.2 %.
* Year = harvest year of the season window (wheat of 1990-91 is 1991; others 1990).
* Rice is published as clean Basmati rice and converted to **paddy** (what farmers sell) with the
  Agriculture Policy Institute factor rice = 0.666 × paddy (Wheat Policy Analysis 2023-24, annex XVII,
  https://api.gov.pk/SiteImage/Policy/Wheat%20Policy%20Analysis%20For%202023-24%20Crop.pdf).
* Cotton is seed cotton (phutti). Maize is autumn plus spring combined, while the model's weather window is
  the spring season (notebook choice): a known mismatch.
* Values outside a plausible range are left out and listed by the importer (6 rows).
* District boundaries changed over the years (for example Chiniot, Kot Addu, Taunsa were split off); the
  published figures are used as they are.

### Weather

`python -m agrioptima_ml.data_prep --no-synthetic` with no weather file downloads
https://power.larc.nasa.gov/ ; the result was saved as the raw file so training is repeatable offline.

### Prices and markets (`scripts/import_amis_prices.py`)

* Source: http://www.amis.pk/ "Prices by commodity" (fair-average-quality price, per 100 kg → per 40 kg).
  Today's pages (2026-11-29) plus dated copies kept by the Internet Archive. Run it daily to build history.
* Rice = Paddy Basmati; cotton = seed cotton; potato = fresh; mango = average of Chounsa and Sindhri.
* **Few markets quote grains on a given day** (2026-11-29, a Sunday: wheat 5, paddy 3, cotton 3, maize 7;
  vegetables 47-48). Mango is out of season (latest quotes August 2026). Archived days are too sparse for a
  real time series.
* **No sugarcane prices**: cane is sold to mills; the app says so.
* A quote more than 3× from the day's median is dropped as a typing error.
* Locations (`data/external/amis_markets.csv`): a mapped OpenStreetMap marketplace for 10 towns, otherwise
  the town centre (`coords_approximate`). The AMIS "Markets in the Punjab" directory is a scanned document
  and was not transcribed.

## 5. Costs, prices and water (`config.py`)

* **Cost per acre**: Crop Reporting Service "Weighted Average Cost of Production" 2023-24, delivered to the
  mandi or mill gate, from the table "Cost of Production / Indicative Price of Crops 2001-02 to 2023-24" and
  the per-crop sheets (`crs-agripunjab.punjab.gov.pk/system/files/`, read through the Internet Archive
  because the site refused connections). Per acre with rent: wheat 104,292; Basmati paddy 108,969; seed
  cotton 116,930; hybrid maize 118,139; sugarcane 221,813; potato 261,819; tomato 224,164.
* The planner uses cost **without land rent** (rent inside those totals: wheat 35,000; paddy, cotton, maize
  25,000; sugarcane 70,000; tomato 40,000). **Potato rent 35,000 is an assumption** (only the 2022-23 potato
  sheet, with 25,000, was available).
* These are 2023-24 costs used with 2026 prices. **Update them when newer sheets are published.**
* **Vegetable planning price (2026-11-30 fix).** The planner used to value a potato or tomato harvest at
  today's mandi average (tomato Rs 3,870 per 40 kg on 29 Nov 2026, against Rs 1,452 in the cost sheet),
  which made vegetable profit several times too high, because the crop is sold months later and its price
  swings with the season (tomato quotes in the file range from about Rs 1,000 to Rs 4,800). It now plans
  with the price of the same 2023-24 cost sheet and only reports today's quote. Grains still use recent
  mandi averages. The market finder still uses today's prices, which is right for selling today.
* **Reference prices** (used only if the price file has none for a crop): the crop price of the same cost
  sheets (wheat 4,100; paddy 4,678; phutti 8,500; maize 2,659; potato 1,278; tomato 1,452) and, for
  sugarcane, Rs 460 reported for the 2025-26 season (Profit by Pakistan Today, 12 February 2026, a news
  figure with no named source). Mango 5,000 is an assumption.
* **Vegetable yields**: district low / median / high of the 2022-25 records (Punjab percentiles for a
  district with fewer than two years). The old assumed bands are used only if that file is missing.
* **Water**: midpoints of FAO, *Irrigation Water Management: Irrigation Water Needs*, Training Manual No. 3,
  Table 5 (https://www.fao.org/4/s2022e/s2022e02.htm): wheat 450-650 mm, rice 450-700, cotton 700-1300,
  maize 500-800, sugarcane 1500-2500, potato 500-700, tomato 400-800. Canal losses and paddy flooding are
  excluded, so real demand is higher.

## 6. Roads, speeds, transport and spoilage

* OpenStreetMap roads (motorway, trunk, primary, secondary), Pakistan only: 20,590 nodes, 39,581 edges.
  Map data © OpenStreetMap contributors (ODbL).
* **Speed**: modelled moving speed of a loaded mini-truck by class (assumption: 80 / 60 / 50 / 40 km/h),
  lowered to 80 % of a tagged speed limit. For scale: heavy-vehicle limits restored in June 2026 are
  110 km/h on motorways and about 90 on highways (news reports), while long-haul truck journey speeds
  *including stops* are 20-25 km/h (World Bank trucking review; FCDO High Volume Transport study).
* **Roughness**: no public per-road measurements were found. Tags are used where mappers set them
  (`smoothness`, or an unpaved `surface`), covering only **2.9 % of road length**; the rest takes the
  midpoint of its class range. The numeric scale is an assumption. (The earlier random variation was
  removed.)
* **Vehicle** (assumption, partly checked): 3 t truck, Rs 120 per km (+30 % at roughness 1), Rs 25 per 40 kg
  loading, Rs 1,500 minimum. Diesel was about Rs 346 a litre in late November 2026 (news reports); at an
  assumed 8-10 km per litre fuel is Rs 35-45 per km, and Rs 120 allows for the return trip, driver and
  upkeep. Loading Rs 25 per 40 kg is close to the transport labour in the 2023-24 cost sheets (about Rs 14
  potato, 27 wheat, 41 tomato).
* **Spoilage** (assumption): `loss = 1 − exp(−Σ k·hours)`, `k = k_ref · Q10^((T−25)/10) · (1 + damage ·
  roughness)`. No published per-hour rates were found. Reported *transport* losses (about 4 % for potato in
  Swat, about 10 % for tomato in a Lahore study) are higher than the model gives for a few hours, mainly
  because loading and handling damage is not modelled. Use the figures to compare routes, not as forecasts
  of loss.
* **Temperature**: monthly day/night means of the nearest district, one value per trip.
* **Weak evidence, marked as such**: the speed limits, truck journey speeds, diesel price and transport-loss
  percentages in this section were taken from web search summaries of news items and studies; the original
  studies were **not read**. Check them before quoting them. Links: speed limits
  https://en.dailypakistan.com.pk/20-Jun-2026/motorists-get-relief-as-120-km-h-motorway-speed-limit-restored-after-fuel-crisis-eases ;
  journey speed https://transport-links.com/fcdo-publications/pakistan-road-freight-industry-the-productivity-and-time-use-of-commercial-vehicles/
  and https://documents1.worldbank.org/curated/en/649241468155983939/pdf/579680WP0road0Box353787B01PUBLIC1.pdf ;
  diesel https://www.archyde.com/pakistan-cuts-petrol-by-re1-to-rs313-diesel-by-rs2-to-rs346-for-november-27/ .

## 7. Other assumptions

* Seasons: rabi = wheat, potato, tomato; kharif = rice, cotton, maize, sugarcane.
* Soil classes (acidic, low nitrogen, dry) are rules of thumb.

## 8. Search algorithms

* Own binary-heap Dijkstra and A*; NetworkX is only the container and the test oracle.
* A* heuristic `r · haversine(n, target)`, `r = min over edges (cost / straight length)`: admissible and
  consistent for non-negative weights.
* Pareto label-setting over (time, distance, rough-km, decay) with caps (12 labels per node, 150,000 total,
  8 routes); `search.truncated` reports a cap.
* Trips of 8 km or less may use an assumed direct village road.

## 9. Allocation

* Integer 0.5-acre knapsack; `(1−λ)·median + λ·low`; diversity limit 60 % (relaxed with one crop, and said).
* Potato and tomato are opt-in. Shadow prices come from the LP relaxation.

## 10. API

* Tables keep `lat`/`lon`; on PostgreSQL a generated PostGIS `geom` column with a GiST index is added.
* Migrations and seeding run at startup; reference tables reload when the CSV files change (verified: an
  existing database with synthetic markets was replaced by the real ones on restart).
* Without `JWT_SECRET`, development uses a random per-process secret; production refuses to start.
* Default forecast year is the year after the newest yield for that district and crop.
* **Language**: `Accept-Language: ur` returns server sentences in Urdu (`ml/agrioptima_ml/i18n.py`). The
  project owner checked the Urdu on 2026-11-29. Not
  translated: field-level explanations from the validation library (Urdu names the fields), mandi names,
  and the stored model card.
* `prediction_log` stores route geometries only as a point count. The rate limiter is in memory, off by
  default.

## 11. Digital mandi and escrow

* Ascending auction: reserve price, minimum step Rs 10, no bidding on your own lot, seller may accept early
  or withdraw while there are no bids; at the end time the best bid wins (settled when next viewed).
  PostgreSQL row locks stop two bids winning together (tested).
* **Escrow is simulated.** It records the steps (paid, delivered, received, dispute, refund) and who may
  take each one. **No money is held or moved**; the API and every screen say so. A dispute ends only when
  the side that would lose agrees; there is no arbitrator.
* Real use needs a licensed payment provider, identity checks, a dispute process, terms of use and the
  permission of the agricultural-marketing regulator. None of that is built or claimed.
* Bidders see each other's prices but not names; usernames are never shown.

## 12. Flutter app

* `go_router` 17.2.0 and `flutter_riverpod` 3.4.3 are held below the releases that need `material_ui`.
* Water in acre-inches, quantity in maunds; the API receives m³ and kg.
* Offline: the newest 40 read responses are cached per language; digital-mandi data is never cached.
* Release Android builds allow HTTPS only. `kotlin.incremental=false` works around a two-drive build
  failure on Windows.

## 13. What was run on a device

`integration_test/device_test.dart` passed on an Android 15 (API 35) emulator against the Docker API with
PostgreSQL: sign-up, a farm placed from GPS (the emulator's test position was read back exactly), soil,
forecast with its warnings, planting plan, best market and routes, price chart, publishing and withdrawing a
mandi lot, and the Urdu screens with Urdu server warnings. Notes for repeating it: start the emulator with
`-no-passive-gps` (otherwise it overrides `adb emu geo fix`); a fresh install asks for the location
permission, which must be allowed; Google's "location accuracy" consent can be declined. **Not run on a
physical phone; iOS was never built.**

Re-run on 2026-12-01 after the redesign: the app installed, got the location permission and signed up, but
the emulator's System UI kept freezing (44 "not responding" notices, no network for map tiles) and the run
hit its 8-minute limit. The 34 widget tests and the live end-to-end test pass on the new design.

## 14. Python and packaging

* Code targets Python 3.11+. The Docker image uses 3.11; `make setup train test lint` was run on 3.11 in a
  Linux container. Windows development used 3.12.
* `ml/constraints.txt` pins transitive dependencies; `pandas` is held at 2.x. `tasks.ps1` mirrors the
  Makefile for Windows without `make`.

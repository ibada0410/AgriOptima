<p align="center">
  <img src="docs/images/banner.png" alt="AgriOptima: from soil to sale, with numbers" width="100%">
</p>

<p align="center">
  <img alt="Python 3.11+" src="https://img.shields.io/badge/Python-3.11%2B-14532D?logo=python&logoColor=white">
  <img alt="Flutter 3.47" src="https://img.shields.io/badge/Flutter-3.47-14532D?logo=flutter&logoColor=white">
  <img alt="FastAPI" src="https://img.shields.io/badge/FastAPI-0.165-14532D?logo=fastapi&logoColor=white">
  <img alt="PostgreSQL + PostGIS" src="https://img.shields.io/badge/PostgreSQL-PostGIS-14532D?logo=postgresql&logoColor=white">
  <img alt="278 tests passing" src="https://img.shields.io/badge/tests-278%20passing-C6F432">
  <img alt="English and Urdu" src="https://img.shields.io/badge/language-English%20%7C%20%D8%A7%D8%B1%D8%AF%D9%88-F2B134">
</p>

**AgriOptima** is a phone app for small farmers in Punjab, Pakistan. A farmer drops one pin on their field
and gets four answers: **how healthy the soil is, which crops suit it, how much of each to plant, and which
market leaves the most money after the road.** It is a BS Computer Science capstone (Design and Analysis
of Algorithms): a machine-learning pipeline, our own route-search engine, an optimiser, a server and a
Flutter app in English and Urdu.

**Project website:** [`site/index.html`](site/index.html), published at
<https://ibada0410.github.io/AgriOptima/> once GitHub Pages is switched on
([how](#publish-the-website)).

| Home | Crop advice | Planting plan | Best market | اردو |
|:---:|:---:|:---:|:---:|:---:|
| <img src="site/assets/02_home.webp" width="160" alt="Home dashboard"> | <img src="site/assets/05_crops.webp" width="160" alt="Ranked crops"> | <img src="site/assets/09_plan_result.webp" width="160" alt="Planting plan donut"> | <img src="site/assets/11_sell_route.webp" width="160" alt="Route to the market"> | <img src="site/assets/12_urdu_home.webp" width="160" alt="Home in Urdu"> |

> [!IMPORTANT]
> **Read before trusting any number.** Harvests, growing costs, weather, market prices and roads are **real
> public data**. **Soil samples are still synthetic**, and truck costs, speeds, road roughness and spoilage
> rates are **estimates**. Forecasts are tested on real seasons and are only partly reliable (see
> [Results](#results)); the app warns on screen where testing showed weakness. Nothing here is farm advice.
> Sources and every assumption: [docs/DECISIONS.md](docs/DECISIONS.md).

---

## Contents

[What it does](#what-it-does) · [How it works](#how-it-works) · [Results](#results) ·
[Run it (step by step)](#run-it-step-by-step) · [Tests](#tests) · [Data](#data) ·
[Project layout](#project-layout) · [Security](#where-secrets-are-expected) · [Future work](#future-work)

## What it does

| | Feature | What the farmer sees | How it works |
|:---:|---|---|---|
| 🌱 | **Soil report** | pH, nitrogen and moisture at the pin, with a ± range | Ordinary Kriging, checked by leave-one-out cross-validation |
| 🌾 | **Crop advice** | Five crops ranked, low / expected / high harvest, reasons and warnings | Ridge, XGBoost, LightGBM and history forecasts, chosen on held-out years; conformal ranges; SHAP |
| 📊 | **Planting plan** | Acres of each crop within land, money and water | Mixed-integer linear program (PuLP + CBC), shadow prices |
| 🚚 | **Where to sell** | Three markets ranked by money kept, with the road | Own Dijkstra, A* and Pareto search with a heat-and-bumps spoilage model |
| 🏷️ | **Market prices** | Recent government mandi prices | AMIS Punjab price importer |
| 🤝 | **Digital mandi** | Offer a lot, receive bids, follow the deal | Auction with a **simulated** escrow: no money is held or moved |
| 🗣️ | **Urdu and English** | Every screen, right to left, maunds and acres | Flutter localisation + `Accept-Language` on the server |
| 📴 | **Offline** | Last answers shown without internet | Per-language response cache |

## How it works

### The four questions, in one journey

```mermaid
flowchart LR
  pin(["📍 Farmer drops a pin"]) --> soil["🌱 Soil<br/>kriging at the point"]
  soil --> crops["🌾 Crops<br/>forecast + reasons"]
  crops --> plan["📊 Plan<br/>optimiser: land · money · water"]
  plan --> sell["🚚 Sell<br/>route search + spoilage"]
  sell --> mandi(["🤝 Market or digital mandi"])
  classDef step fill:#14532D,stroke:#C6F432,color:#fff
  class soil,crops,plan,sell step
```

### System architecture

```mermaid
flowchart TB
  subgraph DATA["Data (data/raw)"]
    y[("District yields<br/>Punjab CRS")]
    w[("Daily weather<br/>NASA POWER")]
    p[("Mandi prices<br/>AMIS")]
    s[("Soil samples<br/>synthetic")]
    o[("Roads<br/>OpenStreetMap")]
  end
  subgraph ML["Training pipeline (ml/)"]
    prep[data_prep] --> krig[kriging]
    krig --> yld[yield_model]
    graph[logistics.graph]
    bench[benchmarks]
    alloc[allocation demo]
  end
  y & w --> prep
  s --> krig
  o --> graph --> bench
  yld --> art[("ml/artifacts<br/>models · metrics · plots")]
  krig --> art
  graph --> gml[("data/graph<br/>road network")]
  subgraph API["FastAPI server (backend/)"]
    reg[ModelRegistry] --> svc["services<br/>soil · yield · plan · routing · market · auction"]
    svc --> v1["/api/v1 · 33 operations"]
  end
  art & gml --> reg
  p --> db[("PostgreSQL + PostGIS<br/>or SQLite")]
  db <--> svc
  v1 <-->|"JSON + Accept-Language"| app["📱 Flutter app<br/>Android · web"]
```

### How a market is recommended

```mermaid
sequenceDiagram
  autonumber
  participant F as Farmer (app)
  participant A as Server
  participant G as Road graph
  F->>A: crop, quantity, farm location
  A->>A: latest prices per mandi (≤ 35 days old)
  A->>A: trip temperature for the month and hour
  A->>G: one Dijkstra run from the farm
  G-->>A: cost, hours, km and spoilage to every mandi
  A->>A: keep = price × quantity × (1 − loss) − transport
  A-->>F: top 3 mandis with their roads
```

### How a forecast method is chosen (no peeking at the test years)

```mermaid
flowchart LR
  tr["Train<br/>≤ 2015"] --> cand["Candidates<br/>ridge · XGBoost · LightGBM<br/>last year · 3-year average"]
  cand --> val{"Best on validation<br/>2016–2018?"}
  val --> refit["Refit on 2003–2018"]
  val --> band["Conformal 80 % range<br/>from validation errors"]
  refit & band --> test["Test once<br/>2019 onwards"]
  test --> warn["App warns where the test<br/>shows weakness"]
```

### The algorithms

| Algorithm | Where | Complexity | Checked by |
|---|---|---|---|
| Dijkstra (binary heap, early exit) | `ml/agrioptima_ml/logistics/search.py` | O((V + E) log V) | equals NetworkX on every benchmark query |
| A* with an admissible, consistent haversine bound | same | O((V + E) log V), far fewer nodes in practice | proof in the docs; heuristic tested at every node |
| Pareto label-setting (time, km, roughness, spoilage) | same | exponential worst case, capped | equals brute force on 40 random graphs |
| Mixed-integer knapsack | `ml/agrioptima_ml/allocation/milp.py` | NP-hard in general; CBC branch and bound | constraints on 30 random problems; brute force |
| Ordinary Kriging | `ml/agrioptima_ml/kriging.py` | O(n³) per fit | leave-one-out against IDW, random forest, mean |

On the real Punjab road network (20,590 junctions, 39,581 road links), A* checks **36–68 % fewer
junctions** than Dijkstra and finds the same best route. Farm near Faisalabad to Lahore (151 km):
Dijkstra 6,275 junctions, A* 2,176.

## Results

Forecasts tested on real seasons from 2019 onwards, after choosing each crop's method on 2016–2018:

| Crop | Method chosen | Test R² | Typical miss | "Same as last year" | Real harvest inside the 80 % range |
|---|---|---:|---:|---|---:|
| Wheat | 3-year average | 0.78 | 6.8 % | slightly better (6.4 %) | 70 % |
| Rice | last year's yield | 0.41 | 7.9 % | same method | 74 % |
| Cotton | 3-year average | 0.33 | 21.9 % | worse (27.3 %) | 52 % |
| Maize | ridge regression | 0.35 | 18.0 % | worse (18.8 %) | 62 % |
| Sugarcane | last year's yield | 0.50 | 8.8 % | same method | 70 % |

* The proposal's target of R² 0.82 is **not met** by any crop, and no range reaches 80 %.
* The first real-data run (notebook method only) scored wheat 0.05, rice 0.01, cotton 0.25, maize 0.35,
  sugarcane 0.00. The history forecasts were then added as candidates. That change was made **after**
  seeing those test results, so treat the new figures as a first estimate
  ([details](docs/DECISIONS.md#forecast-upgrade-2026-11-30-and-what-it-means-for-the-test-figures)).
* Vegetable plans use the official cost-sheet price, not today's mandi price, because the harvest is sold
  months later.

Full metrics, plots and limitations: [docs/REPORT_NOTES.md](docs/REPORT_NOTES.md) and the
[model card](ml/artifacts/model_card.md).

## Run it (step by step)

There are two ways. **Docker** is the easiest and matches how the project was tested with PostgreSQL. The
**local** way needs no Docker and uses a small SQLite file.

### Option A: Docker (recommended)

1. Install [Git](https://git-scm.com/downloads) and [Docker Desktop](https://www.docker.com/products/docker-desktop/), then start Docker Desktop.
2. Get the code:
   ```bash
   git clone https://github.com/ibada0410/AgriOptima.git
   cd AgriOptima
   ```
3. Create your settings file from the template:
   ```bash
   cp .env.example .env
   ```
   Open `.env` and fill in `POSTGRES_PASSWORD` (letters and digits) and `JWT_SECRET`. Make a secret with
   `python -c "import secrets; print(secrets.token_urlsafe(48))"`.
4. Train the models (a few minutes; only needed once, or after the data changes):
   ```bash
   docker compose run --rm api python -m agrioptima_ml.pipeline --all
   ```
5. Start the server and database:
   ```bash
   docker compose up --build
   ```
6. Open <http://localhost:8000/docs> to try every API operation in the browser.

### Option B: on your computer (Windows)

1. Install [Python 3.11 or newer](https://www.python.org/downloads/) (tick *Add python.exe to PATH*).
2. In PowerShell, inside the project folder, set up, train and test everything:
   ```powershell
   .\tasks.ps1 all
   ```
3. Start the server:
   ```powershell
   .\tasks.ps1 api
   ```
   It listens on <http://localhost:8000>. Without trained models it still starts and answers `503` with
   instructions.

On Linux or macOS use `make all` and `make api` instead.

### Run the app

1. Install [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer.
2. With the server running, open the app in Chrome:
   ```powershell
   .\tasks.ps1 app
   ```
3. For Android, build a debug APK and install it:
   ```powershell
   .\tasks.ps1 apk -ApiUrl http://<your PC's LAN IP>:8000
   ```
   The file is `mobile/build/app/outputs/flutter-apk/app-debug.apk`. Allow Python through the Windows
   firewall on your private network.

| Where the app runs | Server address to use |
|---|---|
| Android emulator | `http://10.0.2.2:8000` (default) |
| Phone on the same Wi-Fi | `http://<your PC's LAN IP>:8000` (set it in the app's Settings) |
| Chrome on this PC | `http://localhost:8000` |

### Publish the website

The page in `site/` deploys with [.github/workflows/pages.yml](.github/workflows/pages.yml). On GitHub open
**Settings → Pages**, set **Source** to **GitHub Actions**, then push or run the workflow from the
**Actions** tab.

## Tests

| Command | Covers | Result |
|---|---|---|
| `.\tasks.ps1 test` / `make test` | pipeline, search vs NetworkX and brute force, MILP, every API operation | 161 ML + 83 server (on PostgreSQL) |
| `.\tasks.ps1 test-app` / `make test-app` | `flutter analyze`, widget and repository tests | 34 |
| `flutter test test/e2e_live_test.dart --dart-define=E2E_API_URL=http://127.0.0.1:8000` | full walk through the app against a running server | passed |
| `flutter test integration_test/device_test.dart -d emulator-5554` | the real app on an Android emulator, GPS included | passed on the earlier design; on the new design it got through sign-up before the overloaded emulator timed out |

## Data

All data files live in `data/raw/`. Two importers rebuild them from public sources:

```bash
pip install -r scripts/requirements.txt
python -I scripts/import_crs_yields.py --download   # district yields -> yields.csv, vegetable_yields.csv
python scripts/import_amis_prices.py                # today's mandi prices (run daily to build history)
python -m agrioptima_ml.pipeline --all              # retrain, then restart the server
```

Any other source works too: put files with these columns in `data/raw/` and re-run the pipeline, with no
code changes. Leave out `is_synthetic` (or set it to `False`) for real data.

| File | Columns | Source today |
|---|---|---|
| `yields.csv` | district, year, crop, yield_t_ha | Punjab Crop Reporting Service, 1985–2025 |
| `vegetable_yields.csv` (optional) | district, year, crop, yield_t_ha | same, potato and tomato |
| `weather_daily.csv.gz` | district, date, tmean, tmax, tmin, rain, solar | NASA POWER, 2002–2025 |
| `soil_points.csv` | lat, lon, ph, nitrogen_pct, moisture_pct | **synthetic** |
| `mandis.csv` | name, lat, lon, district, crops_accepted (`;` separated) | AMIS markets, OpenStreetMap |
| `mandi_prices.csv` | mandi, crop, date, price_pkr_per_40kg | AMIS Punjab |

`AGRIOPTIMA_NOTEBOOK_MODE=1` reruns the original notebooks' method (used to check that the pipeline
reproduces them exactly on their synthetic data, in `data/synthetic/`).

## Project layout

```
AgriOptima/
├── notebooks/     the three original research notebooks (unchanged)
├── data/          raw/ (inputs) · external/ (source PDFs) · synthetic/ · processed/ · graph/
├── ml/            agrioptima_ml: data_prep, kriging, yield_model, logistics/, allocation/ · tests · artifacts
├── backend/       FastAPI app, Alembic migrations, tests, Dockerfile
├── mobile/        Flutter app: lib/ (core, features, widgets) · test/ · integration_test/
├── site/          project website (GitHub Pages)
├── scripts/       data importers, report and API doc generators, notebook comparison
└── docs/          DECISIONS.md · API.md · REPORT_NOTES.md · URDU_REVIEW.md · IOS.md
```

## Where secrets are expected

| Secret / setting | Where | Notes |
|---|---|---|
| `JWT_SECRET` | `.env` or host environment | at least 32 random characters; required when `ENVIRONMENT=production` |
| `POSTGRES_PASSWORD` | `.env` | used by both containers; keep URL-safe |
| `DATABASE_URL` | environment | contains the database password |
| `CORS_ORIGINS` | environment | list your web origins; localhost is allowed only outside production |
| `RATE_LIMIT_PER_MINUTE` | environment | off by default; use a shared store behind several instances |
| Android release signing key | `mobile/android/key.properties` and keystore | not created; release builds use the debug key |
| Application ID | `mobile/android/app/build.gradle.kts` | `pk.agrioptima.agrioptima`, change before publishing |

No secret is committed: `.env` is ignored by git and `.env.example` holds placeholders only. Before going
live also serve the API over HTTPS, set `ENVIRONMENT=production`, add password reset and login throttling,
review `prediction_log` retention (it stores farm coordinates), keep the database and Adminer ports closed,
and use a map tile provider whose terms allow your traffic.

## Future work

* Real soil measurements, the one synthetic input left.
* Confirm the forecast accuracy on seasons not yet published (2026 onwards); weather forecasts as inputs.
* A daily price import to build real price history; surveyed market locations; newer cost sheets.
* Real payments for the digital mandi: a licensed payment provider, identity checks, dispute handling and
  regulatory permission.
* iPhone build (see [docs/IOS.md](docs/IOS.md)), release signing, testing on physical phones and with
  farmers.

## Documents

* [Decisions, sources and assumptions](docs/DECISIONS.md)
* [API reference with real examples](docs/API.md)
* [Report notes: metrics, plots, limitations](docs/REPORT_NOTES.md)
* [Urdu and English text side by side](docs/URDU_REVIEW.md)
* [Building for iPhone](docs/IOS.md)
* [Model card](ml/artifacts/model_card.md)

---

Data: Punjab Crop Reporting Service, NASA POWER, AMIS Punjab. Map data © OpenStreetMap contributors (ODbL).
AgriOptima is a student prototype, not farming advice.

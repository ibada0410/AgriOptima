# AgriOptima tasks (Linux, macOS, or Windows with GNU make).
# Windows without make: use  .\tasks.ps1 <target>
ifeq ($(OS),Windows_NT)
  PY ?= .venv/Scripts/python.exe
else
  PY ?= .venv/bin/python
endif
API_URL ?= http://10.0.2.2:8000
export PYTHONUTF8 = 1

.PHONY: help setup data train graph seed api test test-ml test-api test-app lint app apk docs all clean

help:
	@echo "setup  data  train  seed  api  test  app  apk  docs  all  lint  clean"

setup:                      ## create .venv and install pinned dependencies
	python -m venv .venv
	$(PY) -m pip install --upgrade pip
	$(PY) -m pip install -c ml/constraints.txt -r ml/requirements.txt -r backend/requirements.txt
	$(PY) -m pip install --no-deps -e ml

data:                       ## weather features, yields and mandi files
	$(PY) -m agrioptima_ml.pipeline --data --market

train:                      ## full pipeline: data, kriging, yield, market, graph, benchmarks
	$(PY) -m agrioptima_ml.pipeline --all

graph:                      ## rebuild the road graph from OpenStreetMap (slow)
	$(PY) -m agrioptima_ml.pipeline --graph --rebuild-graph

seed:                       ## migrate the database and load reference data
	cd backend && ../$(PY) -m app.db.seed --force

api:                        ## run the API on http://0.0.0.0:8000
	cd backend && ../$(PY) -m uvicorn app.main:app --host 0.0.0.0 --port 8000

test: test-ml test-api      ## Python tests

test-ml:
	$(PY) -m pytest ml/tests -q

test-api:
	cd backend && ../$(PY) -m pytest tests -q

test-app:
	cd mobile && flutter analyze && flutter test

lint:
	$(PY) -m ruff check ml backend scripts

app:                        ## run the Flutter app in Chrome against the local API
	cd mobile && flutter pub get && flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

apk:                        ## debug APK (set API_URL to your PC's LAN address for a phone)
	cd mobile && flutter pub get && flutter build apk --debug --dart-define=API_BASE_URL=$(API_URL)

docs:                       ## regenerate docs/API.md and docs/REPORT_NOTES.md (API must be running)
	$(PY) scripts/gen_report.py
	$(PY) scripts/gen_api_docs.py --base-url http://localhost:8000

all: setup train test       ## everything that does not need a running server

clean:
	rm -rf ml/artifacts/*.joblib backend/agrioptima.db

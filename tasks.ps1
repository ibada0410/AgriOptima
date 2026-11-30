# Windows equivalent of the Makefile:  .\tasks.ps1 setup | train | api | test | app | apk | docs | all
param(
    [Parameter(Position = 0)][string]$Task = "help",
    [string]$ApiUrl = "http://10.0.2.2:8000"
)
$ErrorActionPreference = "Stop"
$env:PYTHONUTF8 = "1"
$root = $PSScriptRoot
$py = Join-Path $root ".venv\Scripts\python.exe"

function Invoke-Step([string]$dir, [scriptblock]$cmd) {
    # Python logs to stderr. Windows PowerShell treats redirected stderr as an error,
    # so native commands are judged by their exit code only.
    $ErrorActionPreference = "Continue"
    Push-Location (Join-Path $root $dir)
    try { & $cmd; if ($LASTEXITCODE -ne 0) { throw "Step failed with exit code $LASTEXITCODE" } }
    finally { Pop-Location }
}

function Invoke-Setup {
    if (-not (Test-Path $py)) { Invoke-Step "." { python -m venv .venv } }
    Invoke-Step "." { & $py -m pip install --upgrade pip }
    Invoke-Step "." { & $py -m pip install -c ml/constraints.txt -r ml/requirements.txt -r backend/requirements.txt }
    Invoke-Step "." { & $py -m pip install --no-deps -e ml }
}
function Invoke-Train { Invoke-Step "." { & $py -m agrioptima_ml.pipeline --all } }
function Invoke-Tests {
    Invoke-Step "." { & $py -m pytest ml/tests -q }
    Invoke-Step "backend" { & $py -m pytest tests -q }
}

switch ($Task) {
    "setup" { Invoke-Setup }
    "data"  { Invoke-Step "." { & $py -m agrioptima_ml.pipeline --data --market } }
    "train" { Invoke-Train }
    "graph" { Invoke-Step "." { & $py -m agrioptima_ml.pipeline --graph --rebuild-graph } }
    "seed"  { Invoke-Step "backend" { & $py -m app.db.seed --force } }
    "api"   { Invoke-Step "backend" { & $py -m uvicorn app.main:app --host 0.0.0.0 --port 8000 } }
    "test"  { Invoke-Tests }
    "test-app" { Invoke-Step "mobile" { flutter analyze }; Invoke-Step "mobile" { flutter test } }
    "lint"  { Invoke-Step "." { & $py -m ruff check ml backend scripts } }
    "app"   { Invoke-Step "mobile" { flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000 } }
    "apk"   { Invoke-Step "mobile" { flutter build apk --debug "--dart-define=API_BASE_URL=$ApiUrl" } }
    "docs"  {
        Invoke-Step "." { & $py scripts/gen_report.py }
        Invoke-Step "." { & $py scripts/gen_api_docs.py --base-url http://localhost:8000 }
    }
    "all"   { Invoke-Setup; Invoke-Train; Invoke-Tests }
    default { Write-Output "Usage: .\tasks.ps1 setup|data|train|graph|seed|api|test|test-app|lint|app|apk|docs|all" }
}

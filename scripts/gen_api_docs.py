"""Call every endpoint of a running API with curl and write docs/API.md.

    python scripts/gen_api_docs.py --base-url http://localhost:8000

Creates a throw-away user (random password, never written to the file) and cleans
up the farm and plan it creates.
"""
from __future__ import annotations

import argparse
import json
import secrets
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CURL = shutil.which("curl.exe") or shutil.which("curl")
FARM = {"lat": 31.40, "lon": 73.20}
DEPART = "2026-11-29T06:00:00"


def call(base: str, method: str, path: str, body=None, token: str | None = None) -> tuple[int, object]:
    cmd = [CURL, "-sS", "-X", method, f"{base}{path}", "-w", "\n%{http_code}"]
    if token:
        cmd += ["-H", f"Authorization: Bearer {token}"]
    if body is not None:
        cmd += ["-H", "Content-Type: application/json", "--data-binary", "@-"]
    proc = subprocess.run(cmd, input=json.dumps(body).encode() if body is not None else None,
                          capture_output=True, timeout=180, check=False)
    if proc.returncode != 0:
        raise SystemExit(f"curl failed: {proc.stderr.decode(errors='replace')}")
    text, _, status = proc.stdout.decode("utf-8").rpartition("\n")
    return int(status), (json.loads(text) if text.strip() else None)


def shorten(value, depth: int = 0):
    """Keep examples readable: long lists are cut, floats rounded."""
    if isinstance(value, dict):
        return {k: shorten(v, depth + 1) for k, v in value.items()}
    if isinstance(value, list):
        keep = 3 if depth > 1 else 2
        if value and all(isinstance(v, (int, float, str)) for v in value) and len(value) <= 8:
            return value
        out = [shorten(v, depth + 1) for v in value[:keep]]
        if len(value) > keep:
            out.append(f"... {len(value) - keep} more")
        return out
    if isinstance(value, float):
        return round(value, 5)
    return value


def curl_text(method: str, path: str, body=None, auth: bool = False) -> str:
    parts = [f"curl -X {method} \"http://localhost:8000{path}\""]
    if auth:
        parts.append('-H "Authorization: Bearer $TOKEN"')
    if body is not None:
        parts.append('-H "Content-Type: application/json"')
        parts.append(f"-d '{json.dumps(body)}'")
    return " \\\n  ".join(parts)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--base-url", default="http://localhost:8000")
    ap.add_argument("--out", default=str(ROOT / "docs" / "API.md"))
    args = ap.parse_args()
    base = args.base_url.rstrip("/")
    _, spec = call(base, "GET", "/openapi.json")

    sections: list[str] = []
    covered: set[tuple[str, str]] = set()
    failures: list[str] = []

    def example(title: str, method: str, template: str, path: str, body=None, token=None, expect=200,
                shown_body=None, note: str = ""):
        status, response = call(base, method, path, body, token)
        covered.add((method.lower(), template))
        if status != expect:
            failures.append(f"{method} {path}: expected {expect}, got {status}: {json.dumps(response)[:300]}")
        if isinstance(response, dict) and "access_token" in response:
            response = {**response, "access_token": "<jwt>"}
        request = curl_text(method, path, shown_body if shown_body is not None else body, token is not None)
        out = "(empty body)" if response is None else json.dumps(shorten(response), indent=2, ensure_ascii=False)
        sections.append(f"### {title}\n\n{note + chr(10) + chr(10) if note else ''}```bash\n{request}\n```\n\n"
                        f"Response `{status}`:\n\n```json\n{out}\n```\n")
        return response

    p = "/api/v1"
    sections.append("## Service and lookup data\n")
    example("Health", "GET", f"{p}/health", f"{p}/health")
    for name in ("districts", "crops", "mandis", "presets"):
        example(f"Meta: {name}", "GET", f"{p}/meta/{name}", f"{p}/meta/{name}")

    sections.append("## Soil, yield and planning\n")
    example("Soil at a point", "GET", f"{p}/soil", f"{p}/soil?lat=31.42&lon=73.08")
    example("Soil grid", "GET", f"{p}/soil/grid", f"{p}/soil/grid?crop=wheat&res=8")
    example("Predict yield", "POST", f"{p}/yield/predict", f"{p}/yield/predict",
            {"crop": "wheat", "lat": 31.42, "lon": 73.08})
    example("Crop suitability", "GET", f"{p}/suitability", f"{p}/suitability?district=Faisalabad")
    plan = {"district": "Faisalabad", "season": "kharif", "total_acres": 12, "capital_pkr": 900000,
            "water_m3": 40000, "risk_aversion": 0.3, "max_crop_share": 0.6}
    example("Optimise allocation", "POST", f"{p}/allocation/optimize", f"{p}/allocation/optimize", plan)

    sections.append("## Logistics and market\n")
    route = {"origin": FARM, "destination_mandi": "Lahore Mandi", "crop": "tomato",
             "quantity_kg": 2000, "preset": "freshest", "algorithm": "astar", "departure_time": DEPART}
    example("Route (A*)", "POST", f"{p}/logistics/route", f"{p}/logistics/route", route)
    example("Route (Pareto set)", "POST", f"{p}/logistics/route", f"{p}/logistics/route",
            {**route, "algorithm": "pareto"})
    example("Recommend mandis", "POST", f"{p}/logistics/recommend-mandi", f"{p}/logistics/recommend-mandi",
            {"origin": FARM, "crop": "tomato", "quantity_kg": 2000, "departure_time": DEPART})
    example("Price history", "GET", f"{p}/market/prices", f"{p}/market/prices?crop=wheat&days=30")

    sections.append("## Accounts, farms and saved plans\n")
    creds = {"username": f"docs_{secrets.token_hex(4)}", "password": secrets.token_urlsafe(16)}
    shown = {"username": creds["username"], "password": "<password>"}
    reg = example("Register", "POST", f"{p}/auth/register", f"{p}/auth/register", creds, expect=201,
                  shown_body=shown)
    token = reg["access_token"] if reg and reg.get("access_token") != "<jwt>" else None
    status, fresh = call(base, "POST", f"{p}/auth/login", creds)
    token = fresh["access_token"]
    example("Login", "POST", f"{p}/auth/login", f"{p}/auth/login", creds, shown_body=shown)
    example("Current user", "GET", f"{p}/auth/me", f"{p}/auth/me", token=token)
    farm_body = {"name": "Home field", "lat": 31.40, "lon": 73.20, "acreage": 12.5}
    farm = example("Create farm", "POST", f"{p}/farms", f"{p}/farms", farm_body, token, 201)
    fid = farm["id"]
    example("List farms", "GET", f"{p}/farms", f"{p}/farms", token=token)
    example("Get farm", "GET", f"{p}/farms/{{farm_id}}", f"{p}/farms/{fid}", token=token)
    example("Update farm", "PUT", f"{p}/farms/{{farm_id}}", f"{p}/farms/{fid}", {**farm_body, "acreage": 14}, token)
    saved = example("Save plan", "POST", f"{p}/plans", f"{p}/plans",
                    {"title": "Kharif plan", "farm_id": fid, "payload": {"status": "optimal"}}, token, 201)
    example("List plans", "GET", f"{p}/plans", f"{p}/plans", token=token)
    example("Delete plan", "DELETE", f"{p}/plans/{{plan_id}}", f"{p}/plans/{saved['id']}", token=token, expect=204)
    example("Delete farm", "DELETE", f"{p}/farms/{{farm_id}}", f"{p}/farms/{fid}", token=token, expect=204)

    sections.append("## Digital mandi and simulated escrow\n")

    def second_user() -> str:
        body = {"username": f"docs_buyer_{secrets.token_hex(4)}", "password": secrets.token_urlsafe(16),
                "display_name": "Demo Buyer"}
        status, made = call(base, "POST", f"{p}/auth/register", body)
        if status != 201:
            raise SystemExit(f"could not create the demo buyer: {status}")
        return made["access_token"]

    buyer = second_user()
    lot_body = {"crop": "wheat", "quantity_kg": 4000, "reserve_pkr_per_40kg": 3800, "district": "Faisalabad",
                "note": "Cleaned and bagged", "duration_hours": 48}
    listings = f"{p}/auction/listings"
    one = f"{listings}/{{listing_id}}"
    lot = example("Offer a lot", "POST", listings, listings, lot_body, token, 201)
    example("Browse listings", "GET", listings, f"{listings}?scope=open&crop=wheat", token=buyer)
    example("Place a bid", "POST", f"{one}/bids", f"{listings}/{lot['id']}/bids",
            {"price_pkr_per_40kg": 3900}, buyer, 201)
    example("One listing", "GET", one, f"{listings}/{lot['id']}", token=token)
    sold = example("Accept the best bid", "POST", f"{one}/accept", f"{listings}/{lot['id']}/accept", token=token)
    spare = call(base, "POST", listings, lot_body, token)[1]
    example("Withdraw a lot without bids", "POST", f"{one}/cancel", f"{listings}/{spare['id']}/cancel",
            token=token)
    deal = f"{p}/escrow/{sold['escrow_id']}"
    example("My deals", "GET", f"{p}/escrow", f"{p}/escrow", token=buyer)
    example("One deal", "GET", f"{p}/escrow/{{escrow_id}}", deal, token=buyer)
    example("Record a deal step (no money moves)", "POST", f"{p}/escrow/{{escrow_id}}/actions", f"{deal}/actions",
            {"action": "fund"}, buyer)

    sections.append("## Errors\n")
    example("Validation error", "POST", f"{p}/yield/predict", f"{p}/yield/predict", {"crop": "banana"},
            expect=422)
    example("Not logged in", "GET", f"{p}/farms", f"{p}/farms", expect=401)

    operations = {(m, path) for path, item in spec["paths"].items() for m in item}
    missing = sorted(operations - covered)
    table = ["| Method | Path | Summary |", "|---|---|---|"]
    for path, item in spec["paths"].items():
        for method, op in item.items():
            table.append(f"| {method.upper()} | `{path}` | {op.get('summary', '')} |")
    header = f"""# AgriOptima API

Generated by `scripts/gen_api_docs.py` from the live OpenAPI schema and real curl calls.
Interactive documentation: `http://localhost:8000/docs`.

* All paths are under `/api/v1`.
* Errors always look like `{{"error": {{"code", "message", "details", "request_id"}}}}`.
* Send `Accept-Language: ur` to get server messages in Urdu.
* The digital mandi needs a signed-in user. Its escrow is a **simulation**: no money is held or moved.
* Every prediction payload carries a `synthetic` object. Where a value is `true`, the numbers
  are demonstrations, not real-world facts.
* Long lists in the examples are shortened (`... N more`).

## Endpoints

{chr(10).join(table)}
"""
    Path(args.out).write_text(header + "\n" + "\n".join(sections), encoding="utf-8")
    print(f"Wrote {args.out}: {len(operations)} operations, {len(operations) - len(missing)} exercised")
    if missing:
        print("NOT exercised:", missing)
    for f in failures:
        print("FAILED:", f)
    return 1 if failures or missing else 0


if __name__ == "__main__":
    sys.exit(main())

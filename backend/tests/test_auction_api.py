"""Digital mandi: auction rules, the simulated escrow and who may do what."""
from __future__ import annotations

import secrets
from concurrent.futures import ThreadPoolExecutor
from datetime import UTC, datetime, timedelta

import pytest

from app.models import Listing

from conftest import POSTGRES_ADMIN_URL, assert_error

API = "/api/v1"
LOT = {"crop": "wheat", "quantity_kg": 4000, "reserve_pkr_per_40kg": 3800, "district": "faisalabad",
       "duration_hours": 48}


def person(client, name: str = "") -> dict[str, str]:
    body = {"username": f"+92300{secrets.randbelow(10**7):07d}_{secrets.token_hex(3)}",
            "password": secrets.token_urlsafe(12), "display_name": name}
    response = client.post(f"{API}/auth/register", json=body)
    assert response.status_code == 201, response.text
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


@pytest.fixture
def people(client):
    return person(client, "Seller Sana"), person(client, "Buyer Bilal"), person(client, "Buyer Dua")


def make_lot(client, seller, **change) -> dict:
    response = client.post(f"{API}/auction/listings", json={**LOT, **change}, headers=seller)
    assert response.status_code == 201, response.text
    return response.json()


def bid(client, lot, who, price):
    return client.post(f"{API}/auction/listings/{lot['id']}/bids", json={"price_pkr_per_40kg": price}, headers=who)


def expire(app, lot) -> None:
    with app.state.session_factory() as db:
        db.get(Listing, lot["id"]).ends_at = datetime.now(UTC) - timedelta(minutes=1)
        db.commit()


def test_listing_and_bidding_rules(client, people):
    seller, first, second = people
    lot = make_lot(client, seller)
    assert lot["status"] == "open" and lot["district"] == "Faisalabad" and lot["mine"]
    assert lot["minimum_next_bid_pkr_per_40kg"] == 3800 and lot["escrow_id"] is None
    assert_error(bid(client, lot, seller, 4000), 403, "forbidden")  # own lot
    assert_error(bid(client, lot, first, 3799), 422, "invalid_input")  # below reserve
    assert bid(client, lot, first, 3800).status_code == 201
    assert_error(bid(client, lot, second, 3805), 422)  # less than the minimum step
    after = bid(client, lot, second, 3900).json()
    assert after["best_bid_pkr_per_40kg"] == 3900 and after["bid_count"] == 2
    assert [b["price_pkr_per_40kg"] for b in after["bids"]] == [3900, 3800]
    assert_error(client.post(f"{API}/auction/listings/{lot['id']}/cancel", headers=seller), 409, "conflict")
    assert_error(client.post(f"{API}/auction/listings/{lot['id']}/accept", headers=first), 403, "forbidden")


def test_names_are_private_and_usernames_never_shown(client, people):
    seller, first, second = people
    lot = make_lot(client, seller)
    bid(client, lot, first, 3850)
    seen_by_second = client.get(f"{API}/auction/listings/{lot['id']}", headers=second)
    assert seen_by_second.json()["bids"][0]["bidder"] is None and "+92300" not in seen_by_second.text
    seen_by_seller = client.get(f"{API}/auction/listings/{lot['id']}", headers=seller)
    assert seen_by_seller.json()["bids"][0]["bidder"] == "Buyer Bilal" and "+92300" not in seen_by_seller.text
    nameless = person(client)
    other = make_lot(client, nameless)
    assert other["seller"].startswith("#")


def test_full_deal_with_escrow(client, people):
    seller, buyer, stranger = people
    lot = make_lot(client, seller)
    bid(client, lot, buyer, 4000)
    sold = client.post(f"{API}/auction/listings/{lot['id']}/accept", headers=seller).json()
    assert sold["status"] == "awarded" and sold["escrow_id"]
    assert_error(bid(client, lot, stranger, 5000), 409, "conflict")
    assert client.get(f"{API}/auction/listings/{lot['id']}", headers=stranger).json()["escrow_id"] is None
    deal = f"{API}/escrow/{sold['escrow_id']}"
    mine = client.get(deal, headers=buyer).json()
    assert mine["amount_pkr"] == 400000 and mine["role"] == "buyer" and mine["actions"] == ["fund", "cancel"]
    assert mine["simulated"] is True and "no money" in mine["notice"]
    assert_error(client.get(deal, headers=stranger), 404, "not_found")
    assert_error(client.post(f"{deal}/actions", json={"action": "fund"}, headers=stranger), 404)

    def step(who, action):
        return client.post(f"{deal}/actions", json={"action": action}, headers=who)

    assert_error(step(seller, "fund"), 403, "forbidden")
    assert_error(step(seller, "deliver"), 409, "conflict")  # not paid yet
    assert step(buyer, "fund").json()["status"] == "funded"
    assert_error(step(buyer, "cancel"), 409)  # money is recorded as paid
    assert step(seller, "deliver").json()["status"] == "delivered"
    assert_error(step(seller, "confirm"), 403)
    done = step(buyer, "confirm").json()
    assert done["status"] == "released" and done["actions"] == []
    assert [(e["action"], e["by"]) for e in done["events"]] == [
        ("fund", "buyer"), ("deliver", "seller"), ("confirm", "buyer")]
    assert_error(step(buyer, "dispute"), 409)
    assert_error(step(buyer, "steal"), 422)
    for who in (seller, buyer):
        assert [d["id"] for d in client.get(f"{API}/escrow", headers=who).json()] == [sold["escrow_id"]]
    assert client.get(f"{API}/escrow", headers=stranger).json() == []


@pytest.mark.parametrize("ender, action, result", [
    ("seller", "refund", "refunded"), ("buyer", "release", "released")])
def test_dispute_ends_only_when_the_losing_side_agrees(client, people, ender, action, result):
    seller, buyer, _ = people
    lot = make_lot(client, seller)
    bid(client, lot, buyer, 3800)
    deal = client.post(f"{API}/auction/listings/{lot['id']}/accept", headers=seller).json()["escrow_id"]
    who = {"seller": seller, "buyer": buyer}

    def step(name, act):
        return client.post(f"{API}/escrow/{deal}/actions", json={"action": act}, headers=who[name])

    step("buyer", "fund")
    assert step("buyer", "dispute").json()["status"] == "disputed"
    assert_error(step("buyer" if ender == "seller" else "seller", action), 403)
    assert step(ender, action).json()["status"] == result


def test_end_time_awards_the_best_bid_or_expires(client, app, people):
    seller, first, second = people
    won, empty = make_lot(client, seller), make_lot(client, seller, crop="maize")
    bid(client, won, first, 3900)
    bid(client, won, second, 4100)
    expire(app, won)
    expire(app, empty)
    open_ids = {row["id"] for row in client.get(f"{API}/auction/listings", headers=first).json()}
    assert not open_ids & {won["id"], empty["id"]}
    mine = {row["id"]: row for row in client.get(
        f"{API}/auction/listings", params={"scope": "selling"}, headers=seller).json()}
    assert mine[won["id"]]["status"] == "awarded" and mine[empty["id"]]["status"] == "expired"
    deal = client.get(f"{API}/escrow", headers=second).json()[0]
    assert deal["amount_pkr"] == 410000 and client.get(f"{API}/escrow", headers=first).json() == []
    assert_error(bid(client, won, first, 9000), 409)
    bidding = client.get(f"{API}/auction/listings", params={"scope": "bidding"}, headers=first).json()
    assert won["id"] in {row["id"] for row in bidding}


def test_late_bid_is_refused_even_before_anyone_looked(client, app, people):
    seller, buyer, _ = people
    lot = make_lot(client, seller)
    expire(app, lot)
    assert_error(bid(client, lot, buyer, 3900), 409, "conflict")


def test_cancel_and_filters(client, people):
    seller, buyer, _ = people
    lot = make_lot(client, seller, crop="potato", reserve_pkr_per_40kg=900)
    found = client.get(f"{API}/auction/listings", params={"crop": "potato"}, headers=buyer).json()
    assert lot["id"] in {row["id"] for row in found}
    assert all(row["crop"] == "potato" for row in found)
    assert_error(client.post(f"{API}/auction/listings/{lot['id']}/cancel", headers=buyer), 403)
    assert client.post(f"{API}/auction/listings/{lot['id']}/cancel", headers=seller).json()["status"] == "cancelled"
    assert_error(bid(client, lot, buyer, 950), 409)
    assert_error(client.post(f"{API}/auction/listings/{lot['id']}/accept", headers=seller), 409)


@pytest.mark.parametrize("change", [
    {"crop": "banana"}, {"quantity_kg": 0}, {"reserve_pkr_per_40kg": -1}, {"district": "Karachi"},
    {"duration_hours": 0}, {"duration_hours": 1000}, {"note": "x" * 501}])
def test_listing_validation(client, people, change):
    assert_error(client.post(f"{API}/auction/listings", json={**LOT, **change}, headers=people[0]), 422)


def test_auction_needs_login_and_answers_in_urdu(client, people):
    for method, path in (("get", "/auction/listings"), ("post", "/auction/listings"), ("get", "/escrow")):
        assert_error(getattr(client, method)(API + path), 401, "unauthorized")
    missing = client.get(f"{API}/auction/listings/999999", headers={**people[0], "Accept-Language": "ur"})
    error = assert_error(missing, 404, "not_found")
    assert any("؀" <= ch <= "ۿ" for ch in error["message"])
    assert_error(client.post(f"{API}/auction/listings/{make_lot(client, people[0])['id']}/accept",
                             headers=people[0]), 409)


@pytest.mark.skipif(not POSTGRES_ADMIN_URL, reason="row locks need PostgreSQL (set TEST_POSTGRES_URL)")
def test_simultaneous_bids_cannot_both_win(client, people):
    seller, first, second = people
    for _ in range(5):
        lot = make_lot(client, seller)
        with ThreadPoolExecutor(2) as pool:
            codes = sorted(pool.map(lambda who, lot=lot: bid(client, lot, who, 3900).status_code, (first, second)))
        assert codes == [201, 422]
        assert client.get(f"{API}/auction/listings/{lot['id']}", headers=seller).json()["bid_count"] == 1

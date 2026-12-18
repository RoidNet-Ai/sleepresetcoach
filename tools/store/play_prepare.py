#!/usr/bin/env python3
"""Google Play store preparation for sleepresetcoach (com.roidnet.sleepresetcoach).

Modes (explicit, never chained):
  inspect  Read-only: details, listings, image counts per language/type,
           tracks, bundles, one-time products, edit validate. Creates a
           throwaway edit and deletes it; commits nothing.
  apply    Upload the store listing from fastlane/metadata/android
           (title/short/full + release notes) and the images (icon,
           featureGraphic, 8 phoneScreenshots per language), then commit
           the edit with changesNotSentForReview=true EXPLICITLY.
           Preparation only: this never sends changes for review and
           never creates or touches a production release. If Play rejects
           the parameter because this app is set to auto-send, apply
           ABORTS and discards the edit instead of committing without it
           (unlike a release upload, preparation must not send review).
           Release notes are written onto the existing internal-track
           draft release only (same versionCodes/status/name, notes
           replaced); if there is no internal release, notes are skipped
           with a loud warning, not invented onto production.
           Read-back after commit prints listing + image counts and the
           track state, and fails loudly if counts are short.

Idempotent: listings are PUT with the repo text; each image type is
deleted-then-uploaded inside the same edit, so a re-run converges to
exactly the repo set (1 icon, 1 featureGraphic, 8 phoneScreenshots).

Auth: PLAY_SA_JSON env (the workflow maps secrets.FIREBASE_SA_JSON, the
shared roidnet-ci service account, onto it). Contents never printed.
"""
import glob
import hashlib
import json
import os
import sys

from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

PKG = os.environ.get("PACKAGE_NAME", "com.roidnet.sleepresetcoach")
BASE = ("https://androidpublisher.googleapis.com/androidpublisher/v3"
        "/applications/" + PKG)
UPLOAD = ("https://androidpublisher.googleapis.com/upload/androidpublisher"
          "/v3/applications/" + PKG)
META = "fastlane/metadata/android"
# Play language -> repo folder (identical names in this repo).
LOCALES = ("en-US", "ar")
IMAGE_TYPES = ("icon", "featureGraphic", "phoneScreenshots")
PRODUCTS = ("pro_lifetime", "pro_lifetime_discount")
FAILURES = []


def fail(msg):
    print("FAIL", msg, flush=True)
    FAILURES.append(msg)


def session():
    raw = os.environ.get("PLAY_SA_JSON", "").strip()
    if not raw:
        raise SystemExit("PLAY_SA_JSON env is empty; the workflow must map "
                         "secrets.FIREBASE_SA_JSON (roidnet-ci SA) onto it")
    creds = service_account.Credentials.from_service_account_info(
        json.loads(raw),
        scopes=["https://www.googleapis.com/auth/androidpublisher"])
    return AuthorizedSession(creds)


def show(label, resp, limit=1500):
    print(label, resp.status_code, "" if resp.ok else resp.text[:limit],
          flush=True)
    return resp


def new_edit(s):
    r = show("EDIT create", s.post(BASE + "/edits", json={}))
    if not r.ok:
        raise SystemExit("could not create a Play edit; see error above")
    return r.json()["id"]


def read_text(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read().strip()


def repo_listing(lang):
    folder = os.path.join(META, lang)
    listing = {
        "language": lang,
        "title": read_text(os.path.join(folder, "title.txt")),
        "shortDescription": read_text(
            os.path.join(folder, "short_description.txt")),
        "fullDescription": read_text(
            os.path.join(folder, "full_description.txt")),
    }
    limits = {"title": 30, "shortDescription": 80, "fullDescription": 4000}
    for field, cap in limits.items():
        if not 0 < len(listing[field]) <= cap:
            raise SystemExit(
                f"{lang} {field} is {len(listing[field])} chars; Play "
                f"allows 1-{cap}. Fix the repo file, do not truncate here.")
    return listing


def repo_images(lang):
    folder = os.path.join(META, lang, "images")
    images = {
        "icon": [os.path.join(folder, "icon.png")],
        "featureGraphic": [os.path.join(folder, "featureGraphic.png")],
        "phoneScreenshots": sorted(
            glob.glob(os.path.join(folder, "phoneScreenshots", "*.png"))),
    }
    for kind, files in images.items():
        for path in files:
            if not os.path.isfile(path):
                raise SystemExit(f"missing repo image {path}")
    if len(images["phoneScreenshots"]) != 8:
        raise SystemExit(
            f"{lang} phoneScreenshots: {len(images['phoneScreenshots'])} "
            "files in repo, want exactly 8")
    return images


def release_notes():
    notes = []
    for lang in LOCALES:
        path = os.path.join(META, lang, "changelogs", "default.txt")
        text = read_text(path)
        if not 0 < len(text) <= 500:
            raise SystemExit(
                f"release notes {lang} are {len(text)} chars; Play allows "
                "1-500. Shorten the changelog file.")
        notes.append({"language": lang, "text": text})
        print("NOTE", lang, len(text), "chars from", path, flush=True)
    return notes


def image_counts(s, eid, tag):
    counts = {}
    for lang in LOCALES:
        for kind in IMAGE_TYPES:
            r = s.get(f"{BASE}/edits/{eid}/listings/{lang}/{kind}")
            n = len(r.json().get("images", [])) if r.ok else -1
            counts[(lang, kind)] = n
            print(tag, "IMAGES", lang, kind, n, flush=True)
    return counts


def read_state(s, eid, tag):
    d = s.get(f"{BASE}/edits/{eid}/details")
    print(tag, "DETAILS", d.status_code,
          json.dumps(d.json())[:800] if d.ok else d.text[:500], flush=True)
    lst = s.get(f"{BASE}/edits/{eid}/listings")
    print(tag, "LISTINGS", lst.status_code, flush=True)
    if lst.ok:
        for item in lst.json().get("listings", []):
            print(tag, "LISTING", item.get("language"),
                  "title=", repr(item.get("title")),
                  "short_len=", len(item.get("shortDescription") or ""),
                  "full_len=", len(item.get("fullDescription") or ""),
                  "full_sha=", hashlib.sha256(
                      (item.get("fullDescription") or "")
                      .encode("utf-8")).hexdigest()[:12], flush=True)
    counts = image_counts(s, eid, tag)
    tr = s.get(f"{BASE}/edits/{eid}/tracks")
    print(tag, "TRACKS", tr.status_code, flush=True)
    tracks = tr.json().get("tracks", []) if tr.ok else []
    for track in tracks:
        print(tag, "TRACK", track.get("track"),
              [(x.get("status"), x.get("versionCodes"), x.get("name"),
                [(n.get("language"), len(n.get("text") or ""))
                 for n in x.get("releaseNotes", [])])
               for x in track.get("releases", [])], flush=True)
    b = s.get(f"{BASE}/edits/{eid}/bundles")
    print(tag, "BUNDLES", b.status_code,
          [x.get("versionCode") for x in b.json().get("bundles", [])]
          if b.ok else b.text[:300], flush=True)
    return counts, tracks


def read_products(s, tag):
    for name in PRODUCTS:
        r = s.get(f"{BASE}/oneTimeProducts/{name}")
        if not r.ok:
            print(tag, "PRODUCT", name, r.status_code, r.text[:300],
                  flush=True)
            continue
        for po in r.json().get("purchaseOptions", []):
            regs = po.get("regionalPricingAndAvailabilityConfigs", [])
            us = [c for c in regs if c.get("regionCode") == "US"]
            price = (us[0].get("price") if us else None) or {}
            print(tag, "PRODUCT", name, po.get("purchaseOptionId"),
                  po.get("state"), "regions=", len(regs),
                  "US=", price.get("units"), price.get("currencyCode"),
                  flush=True)


def inspect(s):
    eid = new_edit(s)
    try:
        read_state(s, eid, "INSPECT")
        v = s.post(f"{BASE}/edits/{eid}:validate")
        print("VALIDATE", v.status_code, v.text[:2000], flush=True)
    finally:
        s.delete(f"{BASE}/edits/{eid}")
    read_products(s, "INSPECT")
    print("RESULT inspect done; nothing committed, nothing sent for review")
    return 0


def apply(s):
    listings = {lang: repo_listing(lang) for lang in LOCALES}
    images = {lang: repo_images(lang) for lang in LOCALES}
    notes = release_notes()
    eid = new_edit(s)
    try:
        read_state(s, eid, "BEFORE")
        # Listings (PUT replaces the language listing wholesale).
        for lang in LOCALES:
            r = s.put(f"{BASE}/edits/{eid}/listings/{lang}",
                      json=listings[lang])
            show(f"LISTING PUT {lang}", r)
            if not r.ok:
                fail(f"listing PUT {lang} -> {r.status_code}")
        # Images: delete the type, then upload the repo set, same edit.
        for lang in LOCALES:
            for kind in IMAGE_TYPES:
                r = s.delete(f"{BASE}/edits/{eid}/listings/{lang}/{kind}")
                show(f"IMAGES DELETE {lang} {kind}", r)
                if not r.ok:
                    fail(f"images delete {lang} {kind} -> {r.status_code}")
                    continue
                for path in images[lang][kind]:
                    with open(path, "rb") as fh:
                        data = fh.read()
                    r = s.post(
                        f"{UPLOAD}/edits/{eid}/listings/{lang}/{kind}",
                        params={"uploadType": "media"}, data=data,
                        headers={"Content-Type": "image/png"})
                    show(f"IMAGE UPLOAD {lang} {kind} "
                         f"{os.path.basename(path)} {len(data)}B", r)
                    if not r.ok:
                        fail(f"image upload {path} -> {r.status_code}")
        # Release notes onto the EXISTING internal draft only. Production
        # is never created or touched by preparation.
        tr = s.get(f"{BASE}/edits/{eid}/tracks/internal")
        internal = tr.json() if tr.ok else {}
        releases = internal.get("releases") or []
        if releases:
            for rel in releases:
                rel["releaseNotes"] = notes
            r = s.put(f"{BASE}/edits/{eid}/tracks/internal",
                      json={"track": "internal", "releases": releases})
            show("TRACK internal PUT (release notes only, same releases)", r)
            if not r.ok:
                fail(f"internal track notes PUT -> {r.status_code}")
        else:
            print("WARN no internal-track release exists; release notes "
                  "NOT written anywhere (preparation invents no release). "
                  "Notes stay ready in fastlane changelogs.", flush=True)
        if FAILURES:
            s.delete(f"{BASE}/edits/{eid}")
            print("RESULT apply aborted before commit; edit discarded. "
                  "Failures:", FAILURES)
            return 1
        v = s.post(f"{BASE}/edits/{eid}:validate")
        print("VALIDATE", v.status_code, v.text[:2000], flush=True)
        # Preparation commit: explicitly NOT sent for review. No fallback:
        # if Play refuses the parameter (auto-send app), discard the edit
        # rather than send anything for review by accident.
        r = s.post(f"{BASE}/edits/{eid}:commit",
                   params={"changesNotSentForReview": "true"})
        show("COMMIT prepare (changesNotSentForReview=true)", r)
        if not r.ok:
            s.delete(f"{BASE}/edits/{eid}")
            print("RESULT commit refused; edit discarded, nothing sent. "
                  "If the error says the parameter must not be set, this "
                  "app is on Play auto-send and preparation via API would "
                  "send review: stop and decide with Muhammad.")
            return 1
    except BaseException:
        s.delete(f"{BASE}/edits/{eid}")
        raise
    # Read-back in a fresh edit.
    eid = new_edit(s)
    try:
        counts, _ = read_state(s, eid, "AFTER")
    finally:
        s.delete(f"{BASE}/edits/{eid}")
    read_products(s, "AFTER")
    want = {("en-US", "icon"): 1, ("en-US", "featureGraphic"): 1,
            ("en-US", "phoneScreenshots"): 8,
            ("ar", "icon"): 1, ("ar", "featureGraphic"): 1,
            ("ar", "phoneScreenshots"): 8}
    for key, n in want.items():
        if counts.get(key) != n:
            fail(f"read-back {key} count {counts.get(key)} != {n}")
    if FAILURES:
        print("RESULT apply committed but read-back short:", FAILURES)
        return 1
    print("RESULT Play prepared: listings + icon/feature/8 screenshots per "
          "language committed with changesNotSentForReview=true. Nothing "
          "sent for review, no production release touched.")
    return 0


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "inspect"
    if mode not in ("inspect", "apply"):
        raise SystemExit("usage: play_prepare.py inspect|apply")
    s = session()
    return inspect(s) if mode == "inspect" else apply(s)


if __name__ == "__main__":
    sys.exit(main())

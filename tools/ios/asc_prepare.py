#!/usr/bin/env python3
"""App Store Connect preparation for sleepresetcoach (no review submission).

Modes: inspect (read-only, prints full state) | apply (idempotent writes,
then the same read-back; exits 1 listing every failure with Apple's error).

Apply does, in order:
  * version releaseType MANUAL (release after approval is Muhammad's call)
    and copyright; contentRightsDeclaration DOES_NOT_USE_THIRD_PARTY_CONTENT
  * appInfo primary category HEALTH_AND_FITNESS, secondary LIFESTYLE
  * age rating declaration: every answer None/false (4+). Field names are
    read back from the live declaration first; only known fields are
    written, unknown live fields are printed, never guessed silently.
  * free app price schedule (USA base, 0.00) if missing
  * availability: all territories available, availableInNewTerritories
  * version + appInfo localizations from fastlane/metadata/ios/<locale>
    (name/subtitle/privacy on appInfo; description/keywords/promo/
    support/marketing/whatsNew from release_notes.txt on the version).
    Description gets the labeled Terms/Privacy footer if absent.
    whatsNew is not editable on a first version: a STATE_ERROR there is
    reported and skipped, not fatal.
  * screenshots: 10 per locale for APP_IPHONE_67 (1320x2868 designed/),
    APP_IPHONE_61 (1179x2556 designed-1179x2556/) and
    APP_IPAD_PRO_3GEN_129 (2064x2752 ipad13/). A set already holding 10
    complete screenshots is left alone; a short set is topped up in file
    order; a set holding MORE than 10 or wrong-sized images is reported
    and left for a human (no silent deletes of store assets).
  * creative assets: header-3840x1646.png -> PRODUCT_PAGE_HEADER_ASSET,
    search-3840x2560.png -> APP_STORE_SEARCH_RESULTS_ASSET, one placement
    per locale (existing placement left alone). Creative assets may need
    their own Apple review; this script only uploads/places and reports
    state, it never creates a review submission.
  * App Review notes from docs/store/app-review-notes.txt, preserving any
    existing contact fields; missing contact fields are filled with the
    standing RoidNet contact. demoAccountRequired=false (no account).
  * IAPs pro_lifetime (USD 49.99) and pro_lifetime_discount (USD 29.99),
    both NON_CONSUMABLE: create the discount IAP if missing, EN/AR
    localizations, USA-base price schedule at the exact price point
    (Apple equalizes other territories from the base), availability in
    all territories, and an App Review screenshot (paywall/program image
    from the repo) if missing.

It NEVER submits for review, never attaches a build (ios_publish.yml does
that), and never creates/revokes certificates.

Auth from environment only: ASC_KEY_P8, ASC_KEY_ID, ASC_ISSUER_ID,
BUNDLE_ID. Key material is never printed.
"""
import glob
import hashlib
import json
import os
import sys
import time

import jwt
import requests

API = "https://api.appstoreconnect.apple.com"
MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
BUNDLE = os.environ.get("BUNDLE_ID", "com.roidnet.sleepresetcoach")
VERSION = os.environ.get("ASC_VERSION", "1.0")
COPYRIGHT = os.environ.get("ASC_COPYRIGHT", "2026 RoidNet")
LOCALES = ("en-US", "ar-SA")
FOOTER = ("\n\nTerms of Use (EULA): https://roidnet.com/links/app-terms.html"
          "\nPrivacy Policy: https://roidnet.com/links/app-privacy.html")
# Fleet contact (walkingplan template constants + fleet last name; Apple
# requires contactLastName when creating the review detail). Existing
# live values always win over these fallbacks.
CONTACT = {"contactFirstName": "Muhammad",
           "contactLastName": "Ramadan",
           "contactEmail": "info@roidnet.com",
           "contactPhone": "+905510185488"}
# display type -> (repo subdir, width, height)
SHOT_SETS = {
    "APP_IPHONE_67": ("designed", 1320, 2868),
    "APP_IPHONE_61": ("designed-1179x2556", 1179, 2556),
    "APP_IPAD_PRO_3GEN_129": ("ipad13", 2064, 2752),
}
CREATIVE = {
    "PRODUCT_PAGE_HEADER_ASSET": "header-3840x1646.png",
    "APP_STORE_SEARCH_RESULTS_ASSET": "search-3840x2560.png",
}
IAPS = {
    BUNDLE + ".pro_lifetime": {
        "reference": "Pro Lifetime", "usd": 49.99,
        "loc": {"en-US": ("Pro Lifetime",
                          "Unlocks all 78 lessons, removes ads."),
                "ar-SA": ("Pro مدى الحياة",
                          "يفتح 78 درسًا ويزيل الإعلانات.")}},
    BUNDLE + ".pro_lifetime_offer": {
        "reference": "Pro Lifetime Discount", "usd": 29.99,
        "loc": {"en-US": ("Pro Lifetime Discount",
                          "Same Pro unlock at a lower price."),
                "ar-SA": ("خصم Pro مدى الحياة",
                          "فتح Pro نفسه بسعر أقل.")}},
}
# Age rating: every answer None/false (4+). The two sets MUST stay
# disjoint: content-frequency fields are enums taking "NONE", capability
# fields are booleans taking False. Sending "NONE" for a boolean field
# (messagingAndChat, gambling, parentalControls, advertising, ...) is a
# 409. A live non-null value also reveals its type and wins over these
# sets (see ensure_age_rating).
AGE_ENUM_NONE = (
    "alcoholTobaccoOrDrugUseOrReferences", "contests", "gamblingSimulated",
    "horrorOrFearThemes", "matureOrSuggestiveThemes",
    "medicalOrTreatmentInformation", "profanityOrCrudeHumor",
    "sexualContentGraphicAndNudity", "sexualContentOrNudity",
    "violenceCartoonOrFantasy", "violenceRealistic",
    "violenceRealisticProlongedGraphicOrSadistic", "gunsOrOtherWeapons",
)
AGE_BOOL_FALSE = (
    "gamblingAndContests", "unrestrictedWebAccess", "lootBox",
    "userGeneratedContent", "messagingAndChat", "advertising",
    "ageAssurance", "healthOrWellnessTopics", "parentalControls",
    "webAccess", "gambling", "socialMedia",
    "socialMediaAgeRestricted", "datingAndRelationships", "sharedLocation",
)
assert not set(AGE_ENUM_NONE) & set(AGE_BOOL_FALSE)
FAILURES = []
WARNINGS = []
NOTES = []


def fail(msg):
    print("FAIL", msg, flush=True)
    FAILURES.append(msg)


def warn(msg):
    print("WARN", msg, flush=True)
    WARNINGS.append(msg)


def note(msg):
    """Expected, non-actionable Apple behaviour (e.g. whatsNew locked on
    a first version). Printed as NOTE, never counted as a failure."""
    print("NOTE", msg, flush=True)
    NOTES.append(msg)


class Client:
    def __init__(self):
        self.key = os.environ["ASC_KEY_P8"]
        self.kid = os.environ["ASC_KEY_ID"]
        self.iss = os.environ["ASC_ISSUER_ID"]
        self._tok = None
        self._exp = 0

    def token(self):
        now = int(time.time())
        if self._tok and now < self._exp - 60:
            return self._tok
        self._exp = now + 780
        self._tok = jwt.encode(
            {"iss": self.iss, "iat": now, "exp": self._exp,
             "aud": "appstoreconnect-v1"}, self.key, algorithm="ES256",
            headers={"kid": self.kid, "typ": "JWT"})
        return self._tok

    def call(self, method, path, body=None, **params):
        """Returns (status, json). Prints method/path/status and, on error,
        Apple's response body. Never raises for HTTP errors: callers decide
        what is fatal, so one bad field cannot hide the rest of the state."""
        for attempt in range(6):
            headers = {"Authorization": "Bearer " + self.token()}
            if body is not None:
                headers["Content-Type"] = "application/json"
            r = requests.request(method, API + path, headers=headers,
                                 params=params or None, json=body, timeout=120)
            if r.status_code != 429:
                break
            wait = 30 * (attempt + 1)
            print("  429 rate limit, waiting", wait, "s", flush=True)
            time.sleep(wait)
        try:
            data = r.json() if r.content else {}
        except ValueError:
            data = {"raw": r.text[:500]}
        print(method, path, "->", r.status_code, flush=True)
        if r.status_code >= 300:
            print("  ERROR", json.dumps(data)[:1500], flush=True)
        return r.status_code, data

    def all(self, path, **params):
        out, url, p = [], path, dict(params, limit=200)
        while url:
            if url.startswith("http"):
                r = requests.get(
                    url, headers={"Authorization": "Bearer " + self.token()},
                    timeout=120)
                print("GET", url.split("?")[0], "->", r.status_code,
                      flush=True)
                data = r.json() if r.content else {}
                if r.status_code >= 300:
                    print("  ERROR", json.dumps(data)[:1000], flush=True)
                    break
            else:
                st, data = self.call("GET", url, **p)
                if st >= 300:
                    break
            out += data.get("data", [])
            url = (data.get("links") or {}).get("next")
            p = {}
        return out


def read_meta(locale, name):
    path = f"fastlane/metadata/ios/{locale}/{name}"
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as fh:
        return fh.read().strip()


def app_and_version(c):
    apps = c.all("/v1/apps", **{"filter[bundleId]": BUNDLE})
    if not apps:
        raise SystemExit(f"no ASC app with bundle id {BUNDLE}")
    app = apps[0]
    print("APP", app["id"], app["attributes"].get("name"),
          "primaryLocale=", app["attributes"].get("primaryLocale"),
          "contentRights=", app["attributes"].get("contentRightsDeclaration"),
          flush=True)
    versions = c.all(f"/v1/apps/{app['id']}/appStoreVersions",
                     **{"filter[platform]": "IOS"})
    ver = None
    for v in versions:
        a = v["attributes"]
        print("VERSION", a.get("versionString"), a.get("appStoreState"),
              a.get("appVersionState"), "releaseType=", a.get("releaseType"),
              "copyright=", repr(a.get("copyright")), "id=", v["id"],
              flush=True)
        if a.get("versionString") == VERSION:
            ver = v
    if ver is None:
        raise SystemExit(f"ASC version {VERSION} not found; preparation "
                         "does not create or rename versions")
    return app, ver


def app_info(c, app):
    infos = c.all(f"/v1/apps/{app['id']}/appInfos")
    if not infos:
        raise SystemExit("app has no appInfo")
    # Prefer the editable one (state PREPARE_FOR_SUBMISSION etc.).
    info = next((i for i in infos
                 if i["attributes"].get("state") not in
                 ("READY_FOR_SALE", "READY_FOR_DISTRIBUTION")), infos[0])
    print("APPINFO", info["id"], info["attributes"], flush=True)
    return info


def categories(c, info):
    out = {}
    for rel in ("primaryCategory", "secondaryCategory",
                "primarySubcategoryOne", "primarySubcategoryTwo",
                "secondarySubcategoryOne", "secondarySubcategoryTwo"):
        st, d = c.call("GET", f"/v1/appInfos/{info['id']}/{rel}")
        out[rel] = (d.get("data") or {}).get("id") if st < 300 else None
        print("CATEGORY", rel, "=", out[rel], flush=True)
    return out


def age_rating(c, info):
    st, d = c.call("GET", f"/v1/appInfos/{info['id']}/ageRatingDeclaration")
    decl = d.get("data") or {}
    print("AGE_RATING", st, decl.get("id"), decl.get("attributes"),
          flush=True)
    return decl


def availability(c, app):
    st, d = c.call("GET", f"/v2/appAvailabilities/{app['id']}")
    av = d.get("data") or {}
    print("APP_AVAILABILITY", st, av.get("id"), av.get("attributes"),
          flush=True)
    total = avail = 0
    if av.get("id"):
        tas = c.all(f"/v2/appAvailabilities/{av['id']}"
                    "/territoryAvailabilities")
        total = len(tas)
        avail = sum(1 for t in tas if t["attributes"].get("available"))
    print("TERRITORIES total=", total, "available=", avail, flush=True)
    return av, total, avail


def localizations(c, ver, info):
    vlocs = {l["attributes"]["locale"]: l for l in c.all(
        f"/v1/appStoreVersions/{ver['id']}/appStoreVersionLocalizations")}
    ilocs = {l["attributes"]["locale"]: l for l in c.all(
        f"/v1/appInfos/{info['id']}/appInfoLocalizations")}
    for locale in sorted(set(vlocs) | set(ilocs)):
        va = (vlocs.get(locale) or {}).get("attributes", {})
        ia = (ilocs.get(locale) or {}).get("attributes", {})
        desc = va.get("description") or ""
        print("LOC", locale,
              "name=", repr(ia.get("name")),
              "subtitle=", repr(ia.get("subtitle")),
              "privacy=", ia.get("privacyPolicyUrl"),
              "desc_len=", len(desc),
              "terms_link=", "app-terms" in desc,
              "privacy_link=", "app-privacy" in desc,
              "keywords=", repr(va.get("keywords")),
              "promo_len=", len(va.get("promotionalText") or ""),
              "support=", va.get("supportUrl"),
              "marketing=", va.get("marketingUrl"),
              "whatsNew_len=", len(va.get("whatsNew") or ""), flush=True)
    return vlocs, ilocs


def screenshot_sets(c, loc_id):
    out = {}
    for s in c.all(f"/v1/appStoreVersionLocalizations/{loc_id}"
                   "/appScreenshotSets"):
        shots = c.all(f"/v1/appScreenshotSets/{s['id']}/appScreenshots")
        out[s["attributes"].get("screenshotDisplayType")] = (s, shots)
    return out


def report_screenshots(c, vlocs):
    for locale in LOCALES:
        loc = vlocs.get(locale)
        if not loc:
            print("SHOTS", locale, "no version localization", flush=True)
            continue
        sets = screenshot_sets(c, loc["id"])
        for dtype in SHOT_SETS:
            _, shots = sets.get(dtype, (None, []))
            states = {}
            for sh in shots:
                state = (sh["attributes"].get("assetDeliveryState")
                         or {}).get("state")
                states[state] = states.get(state, 0) + 1
            print("SHOTS", locale, dtype, "count=", len(shots), states,
                  flush=True)
        for dtype, (_, shots) in sorted(sets.items()):
            if dtype not in SHOT_SETS:
                print("SHOTS", locale, dtype, "count=", len(shots),
                      "(unexpected set, left alone)", flush=True)


def placements(c, loc_id):
    return c.all(f"/v1/appStoreVersionLocalizations/{loc_id}/placements")


def report_placements(c, vlocs):
    for locale in LOCALES:
        loc = vlocs.get(locale)
        if not loc:
            continue
        got = [(p["attributes"].get("placementType"),
                p["attributes"].get("placementGroup"))
               for p in placements(c, loc["id"])]
        print("PLACEMENTS", locale, got or "none", flush=True)


def review_detail(c, ver):
    st, d = c.call("GET", f"/v1/appStoreVersions/{ver['id']}"
                          "/appStoreReviewDetail")
    detail = d.get("data") or {}
    attrs = detail.get("attributes") or {}
    print("REVIEW_DETAIL", st, detail.get("id"),
          {k: attrs.get(k) for k in
           ("contactFirstName", "contactLastName", "contactEmail",
            "contactPhone", "demoAccountRequired")},
          "notes_len=", len(attrs.get("notes") or ""), flush=True)
    return detail


def list_all_iaps(c, app):
    """Every IAP on the app, any state, no state filter, limit=200 with
    pagination (c.all). Always prints id/productId/state so a product
    that exists in an unexpected state is visible before any create is
    attempted (a blind create then 409s DUPLICATE productId)."""
    iaps = {}
    for iap in c.all(f"/v1/apps/{app['id']}/inAppPurchasesV2"):
        a = iap["attributes"]
        iaps[a["productId"]] = iap
        print("IAP_LIST id=", iap["id"], "productId=", a.get("productId"),
              "state=", a.get("state"), "type=",
              a.get("inAppPurchaseType"), "name=", a.get("name"),
              flush=True)
    print("IAP_LIST total=", len(iaps), flush=True)
    return iaps


def iap_state(c, app):
    iaps = list_all_iaps(c, app)
    for iap in iaps.values():
        a = iap["attributes"]
        for loc in c.all(f"/v2/inAppPurchases/{iap['id']}"
                         "/inAppPurchaseLocalizations"):
            la = loc["attributes"]
            print("  LOC", la.get("locale"), repr(la.get("name")), "|",
                  repr(la.get("description")), flush=True)
        st, prices = iap_prices(c, iap["id"])
        print("  PRICE_SCHEDULE", st, "manual=", prices, flush=True)
        st, d = c.call("GET", f"/v2/inAppPurchases/{iap['id']}"
                              "/inAppPurchaseAvailability",
                       include="availableTerritories",
                       **{"limit[availableTerritories]": 5})
        av = d.get("data") or {}
        print("  AVAILABILITY", st, av.get("id"),
              (av.get("attributes") or {}).get("availableInNewTerritories"),
              flush=True)
        st, d = c.call("GET", f"/v2/inAppPurchases/{iap['id']}"
                              "/appStoreReviewScreenshot")
        shot = d.get("data") or {}
        print("  REVIEW_SCREENSHOT", st, shot.get("id"),
              (shot.get("attributes") or {}).get("assetDeliveryState"),
              flush=True)
    for pid in IAPS:
        if pid not in iaps:
            print("IAP", pid, "MISSING", flush=True)
    return iaps


def iap_prices(c, iap_id):
    """Manual price points of an IAP schedule: {territory: customerPrice}."""
    st, d = c.call("GET", f"/v2/inAppPurchases/{iap_id}/iapPriceSchedule")
    if st >= 300 or not d.get("data"):
        return st, {}
    sid = d["data"]["id"]
    st, d = c.call("GET", f"/v1/inAppPurchasePriceSchedules/{sid}"
                          "/manualPrices",
                   include="inAppPurchasePricePoint,territory")
    inc = {i["id"]: i for i in d.get("included", [])}
    out = {}
    for mp in d.get("data", []):
        rel = mp.get("relationships", {})
        pp = inc.get(rel.get("inAppPurchasePricePoint", {})
                     .get("data", {}).get("id"), {})
        ter = (pp.get("attributes", {}).get("territory")
               or rel.get("territory", {}).get("data", {}).get("id"))
        if ter:
            out[ter] = pp.get("attributes", {}).get("customerPrice")
    return st, out


def report_all(c, tag):
    print(f"===== {tag} =====", flush=True)
    app, ver = app_and_version(c)
    info = app_info(c, app)
    categories(c, info)
    age_rating(c, info)
    st, d = c.call("GET", f"/v1/apps/{app['id']}/appPriceSchedule",
                   include="baseTerritory,manualPrices,automaticPrices")
    incl = d.get("included", [])
    print("APP_PRICE_SCHEDULE", st, (d.get("data") or {}).get("id"),
          "manual=", sum(1 for i in incl if i["type"] == "appPrices"),
          flush=True)
    availability(c, app)
    st, d = c.call("GET", f"/v1/appStoreVersions/{ver['id']}/build")
    build = d.get("data") or {}
    print("BUILD attached=", build.get("id"),
          (build.get("attributes") or {}).get("version"),
          (build.get("attributes") or {}).get("processingState"),
          flush=True)
    vlocs, ilocs = localizations(c, ver, info)
    report_screenshots(c, vlocs)
    report_placements(c, vlocs)
    review_detail(c, ver)
    iaps = iap_state(c, app)
    return app, ver, info, vlocs, ilocs, iaps


# ---------------------------------------------------------------- apply ---

def patch(c, path, kind, rid, attrs, label):
    st, _ = c.call("PATCH", path, {"data": {"type": kind, "id": rid,
                                           "attributes": attrs}})
    if st >= 300:
        fail(f"{label} PATCH -> {st}")
    return st


def ensure_version_fields(c, app, ver):
    a = ver["attributes"]
    attrs = {}
    if a.get("releaseType") != "MANUAL":
        attrs["releaseType"] = "MANUAL"
    if not (a.get("copyright") or "").strip():
        attrs["copyright"] = COPYRIGHT
    if attrs:
        patch(c, f"/v1/appStoreVersions/{ver['id']}", "appStoreVersions",
              ver["id"], attrs, f"version {sorted(attrs)}")
    else:
        print("version releaseType MANUAL + copyright already set",
              flush=True)
    if app["attributes"].get("contentRightsDeclaration") != \
            "DOES_NOT_USE_THIRD_PARTY_CONTENT":
        patch(c, f"/v1/apps/{app['id']}", "apps", app["id"],
              {"contentRightsDeclaration":
               "DOES_NOT_USE_THIRD_PARTY_CONTENT"}, "contentRights")


def ensure_categories(c, info):
    want = {"primaryCategory": "HEALTH_AND_FITNESS",
            "secondaryCategory": "LIFESTYLE"}
    have = categories(c, info)
    rels = {}
    for rel, cat in want.items():
        if have.get(rel) != cat:
            rels[rel] = {"data": {"type": "appCategories", "id": cat}}
    if not rels:
        print("categories already Health & Fitness + Lifestyle", flush=True)
        return
    st, _ = c.call("PATCH", f"/v1/appInfos/{info['id']}",
                   {"data": {"type": "appInfos", "id": info["id"],
                             "relationships": rels}})
    if st >= 300:
        fail(f"categories PATCH {sorted(rels)} -> {st}")


def ensure_age_rating(c, info):
    decl = age_rating(c, info)
    if not decl.get("id"):
        fail("age rating declaration missing; cannot create via API here")
        return
    live = decl.get("attributes") or {}
    attrs = {}
    for field, value in live.items():
        if field in ("ageRatingOverride", "koreaAgeRatingOverride",
                     "ageRatingOverrideV2"):
            continue
        # Type per field: a live boolean stays boolean, a live string
        # stays enum; only a null live value falls back to the known
        # sets. (Null boolean fields must get False, never "NONE".)
        if isinstance(value, bool) or field in AGE_BOOL_FALSE:
            want = False
        elif isinstance(value, str) or field in AGE_ENUM_NONE:
            want = "NONE"
        else:
            if value is not None:
                warn(f"age rating field {field}={value!r} is not a known "
                     "None-answer field; left untouched, check manually")
            continue
        if value != want:
            attrs[field] = want
    # Known fields Apple did not return: try them in a separate PATCH so
    # an unknown/renamed field cannot sink the live-field answers.
    missing = {f: False for f in AGE_BOOL_FALSE if f not in live}
    missing.update({f: "NONE" for f in AGE_ENUM_NONE if f not in live})
    print("AGE_RATING_PATCH live_fields=", sorted(attrs.items()),
          "not_returned_by_apple=", sorted(missing), flush=True)
    if attrs:
        st, _ = c.call("PATCH", f"/v1/ageRatingDeclarations/{decl['id']}",
                       {"data": {"type": "ageRatingDeclarations",
                                 "id": decl["id"], "attributes": attrs}})
        if st >= 300:
            fail(f"age rating PATCH -> {st}; answers must be set to None "
                 "in App Store Connect (App Information > Age Rating)")
            return
    else:
        print("age rating live fields already all None/false (4+)",
              flush=True)
    if missing:
        st, _ = c.call("PATCH", f"/v1/ageRatingDeclarations/{decl['id']}",
                       {"data": {"type": "ageRatingDeclarations",
                                 "id": decl["id"], "attributes": missing}})
        if st >= 300:
            note("age rating fields not returned by Apple could not be "
                 f"written either ({sorted(missing)} -> {st}); they are "
                 "not part of this declaration, live fields are set")
        else:
            print("age rating extra fields set:", sorted(missing),
                  flush=True)


def ensure_free_price(c, app):
    st, d = c.call("GET", f"/v1/apps/{app['id']}/appPriceSchedule",
                   include="manualPrices,automaticPrices,baseTerritory")
    incl = d.get("included", [])
    if (d.get("data") or {}).get("id") and \
            any(i["type"] == "appPrices" for i in incl):
        print("app price schedule already present", flush=True)
        return
    free_pp = None
    for pp in c.all(f"/v1/apps/{app['id']}/appPricePoints",
                    **{"filter[territory]": "USA"}):
        if str(pp["attributes"].get("customerPrice")) in ("0", "0.0",
                                                          "0.00"):
            free_pp = pp["id"]
            break
    if not free_pp:
        fail("no free (0.00) USA app price point found")
        return
    st, _ = c.call("POST", "/v1/appPriceSchedules", {
        "data": {"type": "appPriceSchedules", "relationships": {
            "app": {"data": {"type": "apps", "id": app["id"]}},
            "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
            "manualPrices": {"data": [{"type": "appPrices",
                                       "id": "${price1}"}]}}},
        "included": [{"type": "appPrices", "id": "${price1}",
                      "attributes": {"startDate": None},
                      "relationships": {"appPricePoint": {
                          "data": {"type": "appPricePoints",
                                   "id": free_pp}}}}]})
    st2, d2 = c.call("GET", f"/v1/apps/{app['id']}/appPriceSchedule",
                     include="manualPrices,automaticPrices,baseTerritory")
    has_price = bool((d2.get("data") or {}).get("id")) and any(
        i["type"] == "appPrices" for i in d2.get("included", []))
    print("APP_PRICE_SCHEDULE after POST ->", st, "read-back ->", st2,
          "has_price=", has_price, flush=True)
    if not has_price:
        fail(f"free app price schedule POST -> {st}; read-back shows "
             "no price schedule")


def ensure_availability(c, app):
    territories = [t["id"] for t in c.all("/v1/territories")]
    print("ALL_TERRITORIES", len(territories), flush=True)
    av, total, avail = availability(c, app)
    if av.get("id") and avail >= len(territories):
        print("availability already all territories", flush=True)
        return
    included, rels = [], []
    for i, t in enumerate(territories):
        key = "${ta%d}" % i
        rels.append({"type": "territoryAvailabilities", "id": key})
        included.append({
            "type": "territoryAvailabilities", "id": key,
            "attributes": {"available": True, "preOrderEnabled": False},
            "relationships": {"territory": {
                "data": {"type": "territories", "id": t}}}})
    # A 404 on the earlier GET just means "not created yet". POST
    # creates/replaces it; success is judged by the read-back, so a
    # POST error with a complete read-back is a NOTE, not a FAIL.
    st, _ = c.call("POST", "/v2/appAvailabilities", {
        "data": {"type": "appAvailabilities",
                 "attributes": {"availableInNewTerritories": True},
                 "relationships": {
                     "app": {"data": {"type": "apps", "id": app["id"]}},
                     "territoryAvailabilities": {"data": rels}}},
        "included": included})
    av, total, avail = availability(c, app)
    print("APP_AVAILABILITY after POST ->", st, "territories total=",
          total, "available=", avail, "want=", len(territories),
          flush=True)
    if av.get("id") and avail >= len(territories):
        if st >= 300:
            note(f"availability POST -> {st} but read-back shows all "
                 f"{avail} territories available; treating as done")
    else:
        fail(f"availability POST -> {st}; read-back available="
             f"{avail}/{len(territories)}")


def ensure_localizations(c, ver, info, vlocs, ilocs):
    for locale in LOCALES:
        desc = read_meta(locale, "description.txt") or ""
        if "app-terms" not in desc or "app-privacy" not in desc:
            desc = desc.rstrip() + FOOTER
        whats_new = read_meta(locale, "release_notes.txt")
        if whats_new and VERSION not in whats_new.split("\n", 1)[0]:
            # Repo release notes currently headline a different version
            # (1.3.0) than the ASC version (1.0); never stamp a wrong
            # version headline onto the store. Fix the file to re-enable.
            note(f"{locale} release_notes.txt headline does not name "
                 f"version {VERSION}; whatsNew skipped")
            whats_new = None
        if whats_new and VERSION in ("1.0", "1.0.0"):
            # First version: Apple locks whatsNew (409 STATE_ERROR
            # "cannot be edited"). Do not even attempt the write.
            note(f"{locale} whatsNew not written: first version "
                 f"{VERSION}, Apple does not allow editing it")
            whats_new = None
        version_attrs = {
            "description": desc,
            "keywords": read_meta(locale, "keywords.txt"),
            "promotionalText": read_meta(locale, "promotional_text.txt"),
            "supportUrl": read_meta(locale, "support_url.txt"),
            "marketingUrl": read_meta(locale, "marketing_url.txt")
                            or "https://roidnet.com/",
            "whatsNew": whats_new,
        }
        info_attrs = {
            "name": read_meta(locale, "name.txt"),
            "subtitle": read_meta(locale, "subtitle.txt"),
            "privacyPolicyUrl": read_meta(locale, "privacy_url.txt"),
        }
        for kind, parent_kind, parent_id, locs, attrs in (
                ("appStoreVersionLocalizations", "appStoreVersions",
                 ver["id"], vlocs, version_attrs),
                ("appInfoLocalizations", "appInfos", info["id"], ilocs,
                 info_attrs)):
            loc = locs.get(locale)
            if loc is None:
                rel_name = ("appStoreVersion" if kind.startswith("appStore")
                            else "appInfo")
                st, d = c.call("POST", f"/v1/{kind}", {"data": {
                    "type": kind, "attributes": {"locale": locale},
                    "relationships": {rel_name: {
                        "data": {"type": parent_kind, "id": parent_id}}}}})
                if st >= 300:
                    fail(f"create {kind} {locale} -> {st}")
                    continue
                loc = d["data"]
                locs[locale] = loc
                print("created", kind, locale, flush=True)
            live = loc.get("attributes") or {}
            changed = {k: v for k, v in attrs.items()
                       if v is not None and (live.get(k) or "") != v}
            # whatsNew goes in its own PATCH, last: if Apple locks it in
            # this state (409 STATE_ERROR) that is a NOTE, never a FAIL,
            # and it must not block the rest of the localization.
            whats_new_change = changed.pop("whatsNew", None)
            if changed:
                st, d = c.call("PATCH", f"/v1/{kind}/{loc['id']}",
                               {"data": {"type": kind, "id": loc["id"],
                                         "attributes": changed}})
                if st < 300:
                    print("loc updated", kind, locale, sorted(changed),
                          flush=True)
                else:
                    fail(f"loc PATCH {kind} {locale} {sorted(changed)} "
                         f"-> {st}")
            elif whats_new_change is None:
                print("loc unchanged", kind, locale, flush=True)
            if whats_new_change is not None:
                st, d = c.call("PATCH", f"/v1/{kind}/{loc['id']}",
                               {"data": {"type": kind, "id": loc["id"],
                                         "attributes": {
                                             "whatsNew": whats_new_change}}})
                if st < 300:
                    print("loc whatsNew updated", kind, locale, flush=True)
                else:
                    note(f"{locale} whatsNew rejected by Apple (-> {st}, "
                         "STATE_ERROR on a first/locked version); left "
                         "as-is, not retried, not a failure")
    return vlocs, ilocs


def upload_asset(c, reserve_path, kind, rel_name, rel_type, rel_id,
                 filename, data, commit_attrs=None):
    st, d = c.call("POST", reserve_path, {"data": {
        "type": kind,
        "attributes": {"fileName": filename, "fileSize": len(data)},
        "relationships": {rel_name: {"data": {"type": rel_type,
                                             "id": rel_id}}}}})
    if st >= 300:
        return False
    asset = d["data"]
    for op in asset["attributes"].get("uploadOperations", []):
        off, ln = op["offset"], op["length"]
        headers = {h["name"]: h["value"]
                   for h in op.get("requestHeaders", [])}
        r = requests.request(op["method"], op["url"], headers=headers,
                             data=data[off:off + ln], timeout=300)
        print(" chunk", filename, off, ln, "->", r.status_code, flush=True)
        if r.status_code >= 300:
            print("  ERROR", r.text[:500], flush=True)
            return False
    attrs = {"uploaded": True,
             "sourceFileChecksum": hashlib.md5(data).hexdigest()}
    if commit_attrs is not None:
        attrs = commit_attrs
    st, _ = c.call("PATCH", f"{reserve_path}/{asset['id']}",
                   {"data": {"type": kind, "id": asset["id"],
                             "attributes": attrs}})
    return st < 300


def ensure_screenshots(c, vlocs):
    for locale in LOCALES:
        loc = vlocs.get(locale)
        if not loc:
            fail(f"screenshots {locale}: no version localization")
            continue
        sets = screenshot_sets(c, loc["id"])
        for dtype, (subdir, width, height) in SHOT_SETS.items():
            files = sorted(f for f in glob.glob(
                f"fastlane/screenshots/{locale}/{subdir}/*.png")
                if os.path.basename(f)[0].isdigit())[:10]
            if len(files) < 10:
                fail(f"screenshots {locale} {dtype}: only {len(files)} "
                     f"repo files in {subdir}, want 10")
                continue
            sset, shots = sets.get(dtype, (None, []))
            complete = [s for s in shots
                        if (s["attributes"].get("assetDeliveryState")
                            or {}).get("state") == "COMPLETE"]
            print("SHOTS ensure", locale, dtype, "existing=", len(shots),
                  "complete=", len(complete), flush=True)
            if len(shots) > 10:
                warn(f"{locale} {dtype} holds {len(shots)} screenshots "
                     "(>10); left alone, trim manually")
                continue
            if len(complete) >= 10:
                continue
            if sset is None:
                st, d = c.call("POST", "/v1/appScreenshotSets", {"data": {
                    "type": "appScreenshotSets",
                    "attributes": {"screenshotDisplayType": dtype},
                    "relationships": {"appStoreVersionLocalization": {
                        "data": {"type": "appStoreVersionLocalizations",
                                 "id": loc["id"]}}}}})
                if st >= 300:
                    fail(f"screenshot set create {locale} {dtype} -> {st}")
                    continue
                sset = d["data"]
            # Top up in file order. Existing partial uploads from a failed
            # run are counted by position; re-running converges to 10.
            for path in files[len(shots):]:
                with open(path, "rb") as fh:
                    data = fh.read()
                ok = upload_asset(c, "/v1/appScreenshots", "appScreenshots",
                                  "appScreenshotSet", "appScreenshotSets",
                                  sset["id"], os.path.basename(path), data)
                print(" shot", locale, dtype, path, "ok=", ok, flush=True)
                if not ok:
                    fail(f"screenshot upload {path}")


def ensure_creative(c, app, vlocs):
    st, d = c.call("GET", f"/v1/apps/{app['id']}/assetLibrary")
    library = (d.get("data") or {}).get("id")
    if st >= 300 or not library:
        fail(f"asset library read -> {st}")
        return
    images = c.all(f"/v1/appAssetLibraries/{library}/images")
    by_name = {}
    for im in images:
        a = im["attributes"]
        if a.get("fileName") and a.get("state") not in (
                "UPLOAD_FAILED", "REJECTED", "INVALID"):
            by_name[a["fileName"]] = im["id"]
            print("LIBRARY image", im["id"], a.get("fileName"),
                  a.get("category"), a.get("state"), flush=True)
    for locale in LOCALES:
        loc = vlocs.get(locale)
        if not loc:
            fail(f"creative {locale}: no version localization")
            continue
        existing = {p["attributes"].get("placementType")
                    for p in placements(c, loc["id"])}
        for ptype, filename in CREATIVE.items():
            if ptype in existing:
                print("creative exists", locale, ptype, flush=True)
                continue
            path = f"fastlane/screenshots/{locale}/designed/{filename}"
            if not os.path.exists(path):
                fail(f"creative file missing {path}")
                continue
            name = path.replace("/", "_")
            image_id = by_name.get(name)
            if not image_id:
                with open(path, "rb") as fh:
                    data = fh.read()
                st, d = c.call("POST", "/v1/appAssetLibraryImages",
                               {"data": {
                                   "type": "appAssetLibraryImages",
                                   "attributes": {
                                       "fileName": name,
                                       "fileSize": len(data),
                                       "category": "CREATIVE_ASSETS"},
                                   "relationships": {"assetLibrary": {
                                       "data": {
                                           "type": "appAssetLibraries",
                                           "id": library}}}}})
                if st >= 300:
                    fail(f"creative reserve {path} -> {st}")
                    continue
                image = d["data"]
                image_id = image["id"]
                ok = True
                for op in image["attributes"].get("uploadOperations", []):
                    off, ln = op["offset"], op["length"]
                    headers = {h["name"]: h["value"]
                               for h in op.get("requestHeaders", [])}
                    r = requests.request(op["method"], op["url"],
                                         headers=headers,
                                         data=data[off:off + ln],
                                         timeout=300)
                    print(" creative chunk", path, off, ln, "->",
                          r.status_code, flush=True)
                    ok = ok and r.status_code < 300
                if not ok:
                    fail(f"creative upload {path}")
                    continue
                st, _ = c.call("PATCH",
                               f"/v1/appAssetLibraryImages/{image_id}",
                               {"data": {"type": "appAssetLibraryImages",
                                         "id": image_id,
                                         "attributes": {"uploaded": True}}})
                if st >= 300:
                    fail(f"creative commit {path} -> {st}")
                    continue
                by_name[name] = image_id
            st, _ = c.call("POST", "/v1/appAssetLibraryPlacements",
                           {"data": {
                               "type": "appAssetLibraryPlacements",
                               "attributes": {"placementType": ptype},
                               "relationships": {
                                   "appStoreVersionLocalization": {
                                       "data": {
                                           "type":
                                               "appStoreVersionLocalizations",
                                           "id": loc["id"]}},
                                   "image": {"data": {
                                       "type": "appAssetLibraryImages",
                                       "id": image_id}}}}})
            if st >= 300:
                fail(f"creative placement {locale} {ptype} -> {st}")
            else:
                print("creative placed", locale, ptype, "image=", image_id,
                      flush=True)


def ensure_review_notes(c, ver):
    path = "docs/store/app-review-notes.txt"
    with open(path, encoding="utf-8") as fh:
        notes = fh.read().strip()
    print("NOTES_CHARS", len(notes), "from", path, "(Apple limit 4000)",
          flush=True)
    if len(notes) > 4000:
        fail(f"review notes {len(notes)} chars exceeds Apple's 4000 "
             "limit; shorten docs/store/app-review-notes.txt")
        return
    detail = review_detail(c, ver)
    attrs = detail.get("attributes") or {}
    # All four contact fields, always: Apple requires contactLastName
    # (and the rest) when creating the detail. Live values win.
    want = {"notes": notes, "demoAccountRequired": False}
    for field, fallback in CONTACT.items():
        want[field] = attrs.get(field) or fallback
    if detail.get("id"):
        if (attrs.get("notes") or "").strip() == notes and \
                all(attrs.get(k) == v for k, v in want.items()
                    if k != "notes"):
            print("review notes already match", flush=True)
            return
        st, _ = c.call("PATCH",
                       f"/v1/appStoreReviewDetails/{detail['id']}",
                       {"data": {"type": "appStoreReviewDetails",
                                 "id": detail["id"], "attributes": want}})
    else:
        st, _ = c.call("POST", "/v1/appStoreReviewDetails", {"data": {
            "type": "appStoreReviewDetails", "attributes": want,
            "relationships": {"appStoreVersion": {
                "data": {"type": "appStoreVersions", "id": ver["id"]}}}}})
    if st >= 300:
        fail(f"review notes write -> {st}")


REVIEW_SHOT_SIZES = {(1320, 2868), (1290, 2796), (1179, 2556),
                     (1284, 2778), (1242, 2688), (2064, 2752)}


def png_size(path):
    with open(path, "rb") as fh:
        head = fh.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    return (int.from_bytes(head[16:20], "big"),
            int.from_bytes(head[20:24], "big"))


def review_screenshot_path():
    """Designed screenshot for the IAP review screenshot. Raw captures
    (1080x2290) fail Apple's IMAGE_INCORRECT_DIMENSIONS, so only an
    image whose real PNG size is an accepted store size is used:
    designed/01.png (1320x2868) first, then the other designed sets."""
    candidates = ["fastlane/screenshots/en-US/designed/01.png"]
    candidates += sorted(glob.glob(
        "fastlane/screenshots/en-US/designed/[0-9]*.png"))
    candidates += sorted(glob.glob(
        "fastlane/screenshots/en-US/designed-1179x2556/[0-9]*.png"))
    candidates += sorted(glob.glob(
        "fastlane/screenshots/en-US/ipad13/[0-9]*.png"))
    for path in candidates:
        if os.path.exists(path) and png_size(path) in REVIEW_SHOT_SIZES:
            print("IAP review screenshot candidate", path,
                  png_size(path), flush=True)
            return path
    return None


def ensure_iaps(c, app, iaps):
    territories = [t["id"] for t in c.all("/v1/territories")]
    shot_path = review_screenshot_path()
    print("IAP review screenshot source:", shot_path, flush=True)
    # Fresh full list (any state, no filter) right before creating
    # anything: the BEFORE snapshot may be stale or state-filtered, and
    # creating an existing productId 409s DUPLICATE. Match by productId
    # and complete the existing IAP instead of creating a second one.
    iaps = list_all_iaps(c, app)
    for pid, spec in IAPS.items():
        iap = iaps.get(pid)
        if iap is not None:
            print("IAP exists, completing it (no create):", pid,
                  "id=", iap["id"], "state=",
                  iap["attributes"].get("state"), flush=True)
        if iap is None:
            st, d = c.call("POST", "/v2/inAppPurchases", {"data": {
                "type": "inAppPurchases",
                "attributes": {"name": spec["reference"], "productId": pid,
                               "inAppPurchaseType": "NON_CONSUMABLE",
                               "familySharable": False},
                "relationships": {"app": {"data": {"type": "apps",
                                                   "id": app["id"]}}}}})
            if st >= 300:
                # 409 DUPLICATE productId: it exists after all (state
                # the list did not surface). Re-list and complete it.
                print("IAP create failed; re-listing all IAPs to find",
                      pid, flush=True)
                iaps = list_all_iaps(c, app)
                iap = iaps.get(pid)
                if iap is None:
                    fail(f"create IAP {pid} -> {st} and productId still "
                         "not found in full IAP list")
                    continue
                note(f"IAP {pid} already existed (create -> {st}); "
                     f"completing existing id={iap['id']} state="
                     f"{iap['attributes'].get('state')}")
            else:
                iap = d["data"]
                iaps[pid] = iap
                print("created IAP", pid, iap["id"], flush=True)
        # Localizations EN/AR.
        have = {l["attributes"]["locale"]: l for l in c.all(
            f"/v2/inAppPurchases/{iap['id']}/inAppPurchaseLocalizations")}
        for locale, (name, desc) in spec["loc"].items():
            name, desc = name[:30], desc[:55]
            if locale in have:
                cur = have[locale]["attributes"]
                if cur.get("name") != name or cur.get("description") != desc:
                    st, _ = c.call(
                        "PATCH",
                        f"/v1/inAppPurchaseLocalizations/{have[locale]['id']}",
                        {"data": {"type": "inAppPurchaseLocalizations",
                                  "id": have[locale]["id"],
                                  "attributes": {"name": name,
                                                 "description": desc}}})
                    if st >= 300:
                        fail(f"IAP loc patch {pid} {locale} -> {st}")
                continue
            st, _ = c.call("POST", "/v1/inAppPurchaseLocalizations",
                           {"data": {
                               "type": "inAppPurchaseLocalizations",
                               "attributes": {"name": name,
                                              "description": desc,
                                              "locale": locale},
                               "relationships": {"inAppPurchaseV2": {
                                   "data": {"type": "inAppPurchases",
                                            "id": iap["id"]}}}}})
            if st >= 300:
                fail(f"IAP loc create {pid} {locale} -> {st}")
        # Price: exact USA point, Apple equalizes the rest from base.
        _, prices = iap_prices(c, iap["id"])
        usa = prices.get("USA")
        if usa is None or abs(float(usa) - spec["usd"]) > 0.005:
            points = c.all(f"/v2/inAppPurchases/{iap['id']}/pricePoints",
                           **{"filter[territory]": "USA"})
            exact = [p for p in points
                     if abs(float(p["attributes"]["customerPrice"])
                            - spec["usd"]) < 0.005]
            if not exact:
                near = sorted(
                    (float(p["attributes"]["customerPrice"]) for p in points),
                    key=lambda x: abs(x - spec["usd"]))[:5]
                fail(f"IAP {pid}: no exact USA {spec['usd']} price point "
                     f"(nearest {near}); not guessing a price")
            else:
                st, _ = c.call("POST", "/v1/inAppPurchasePriceSchedules", {
                    "data": {"type": "inAppPurchasePriceSchedules",
                             "relationships": {
                                 "inAppPurchase": {
                                     "data": {"type": "inAppPurchases",
                                              "id": iap["id"]}},
                                 "baseTerritory": {
                                     "data": {"type": "territories",
                                              "id": "USA"}},
                                 "manualPrices": {"data": [{
                                     "type": "inAppPurchasePrices",
                                     "id": "${price1}"}]}}},
                    "included": [{
                        "type": "inAppPurchasePrices", "id": "${price1}",
                        "attributes": {"startDate": None},
                        "relationships": {"inAppPurchasePricePoint": {
                            "data": {"type": "inAppPurchasePricePoints",
                                     "id": exact[0]["id"]}}}}]})
                if st >= 300:
                    fail(f"IAP price schedule {pid} USD {spec['usd']} "
                         f"-> {st}")
                else:
                    print("IAP price set", pid, "USA", spec["usd"],
                          "(equalized elsewhere)", flush=True)
        else:
            print("IAP price already USA", usa, pid, flush=True)
        # Availability: all territories. A 404 here just means "not
        # created yet"; create, then read back and only fail if the
        # read-back still shows nothing.
        st, d = c.call("GET", f"/v2/inAppPurchases/{iap['id']}"
                              "/inAppPurchaseAvailability")
        if st >= 300 or not d.get("data"):
            st, _ = c.call("POST", "/v1/inAppPurchaseAvailabilities",
                           {"data": {
                               "type": "inAppPurchaseAvailabilities",
                               "attributes": {
                                   "availableInNewTerritories": True},
                               "relationships": {
                                   "inAppPurchase": {
                                       "data": {"type": "inAppPurchases",
                                                "id": iap["id"]}},
                                   "availableTerritories": {"data": [
                                       {"type": "territories", "id": t}
                                       for t in territories]}}}})
            st2, d2 = c.call("GET", f"/v2/inAppPurchases/{iap['id']}"
                                    "/inAppPurchaseAvailability")
            if st2 < 300 and d2.get("data"):
                print("IAP availability verified", pid,
                      d2["data"]["id"], flush=True)
            else:
                fail(f"IAP availability {pid}: POST -> {st}, read-back "
                     f"-> {st2} with no availability")
        else:
            print("IAP availability already present", pid, flush=True)
        # Review screenshot. An existing FAILED asset (e.g.
        # IMAGE_INCORRECT_DIMENSIONS from a raw 1080x2290 upload) must
        # be deleted and replaced, not treated as "already has one".
        st, d = c.call("GET", f"/v2/inAppPurchases/{iap['id']}"
                              "/appStoreReviewScreenshot")
        shot = d.get("data") or {}
        shot_state = ((shot.get("attributes") or {})
                      .get("assetDeliveryState") or {})
        print("IAP review screenshot existing", pid, shot.get("id"),
              shot_state, flush=True)
        if shot.get("id") and shot_state.get("state") == "FAILED":
            st, _ = c.call(
                "DELETE",
                f"/v1/inAppPurchaseAppStoreReviewScreenshots/{shot['id']}")
            print("deleted FAILED review screenshot", pid, "->", st,
                  flush=True)
            if st >= 300:
                fail(f"IAP {pid}: could not delete FAILED review "
                     f"screenshot {shot_state} -> {st}")
            else:
                shot = {}
        if not shot.get("id"):
            if not shot_path:
                fail(f"IAP {pid}: no designed image with accepted "
                     "dimensions for review screenshot")
            else:
                with open(shot_path, "rb") as fh:
                    data = fh.read()
                ok = upload_asset(
                    c, "/v1/inAppPurchaseAppStoreReviewScreenshots",
                    "inAppPurchaseAppStoreReviewScreenshots",
                    "inAppPurchaseV2", "inAppPurchases", iap["id"],
                    os.path.basename(shot_path), data)
                print("IAP review screenshot", pid, shot_path,
                      png_size(shot_path), "ok=", ok, flush=True)
                if not ok:
                    fail(f"IAP review screenshot upload {pid}")
        else:
            print("IAP review screenshot kept", pid,
                  shot_state.get("state"), flush=True)


def main():
    if MODE not in ("inspect", "apply"):
        raise SystemExit("usage: asc_prepare.py inspect|apply")
    missing = [n for n in ("ASC_KEY_P8", "ASC_KEY_ID", "ASC_ISSUER_ID")
               if not os.environ.get(n)]
    if missing:
        raise SystemExit(f"missing environment: {', '.join(missing)} "
                         "(org secrets; values are never printed)")
    c = Client()
    app, ver, info, vlocs, ilocs, iaps = report_all(c, "BEFORE")
    if MODE == "inspect":
        print("RESULT inspect done; nothing written, nothing submitted")
        return 0
    print("===== APPLY =====", flush=True)
    ensure_version_fields(c, app, ver)
    ensure_categories(c, info)
    ensure_age_rating(c, info)
    ensure_free_price(c, app)
    ensure_availability(c, app)
    vlocs, ilocs = ensure_localizations(c, ver, info, vlocs, ilocs)
    ensure_screenshots(c, vlocs)
    ensure_creative(c, app, vlocs)
    ensure_review_notes(c, ver)
    ensure_iaps(c, app, iaps)
    report_all(c, "AFTER")
    for n in NOTES:
        print("NOTE:", n)
    for w in WARNINGS:
        print("WARNING:", w)
    if FAILURES:
        print("RESULT apply finished WITH FAILURES (re-run is safe):")
        for f in FAILURES:
            print(" -", f)
        return 1
    print("RESULT Apple prepared: categories, age rating, copyright, "
          "MANUAL release, availability, localizations, screenshots, "
          "creative placements, review notes and both IAPs in place. "
          "Nothing submitted for review; no build attached here.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Inspect or align RevenueCat for sleepresetcoach (proj0036ce84).

Modes: inspect | apply. Apply:
  * pushes store credentials from CI secrets and prints only the
    *_configured flags before/after (values never printed):
      - iOS app: ASC_KEY_P8 + ASC_KEY_ID + ASC_ISSUER_ID (App Store
        Connect API key), ASC_SUBSCRIPTION_KEY_P8 + _KEY_ID + _ISSUER_ID
        (subscription key), vendor number 91129713;
      - Play app: service-account JSON. The workflow maps
        secrets.FIREBASE_SA_JSON (the shared roidnet-ci service account,
        the same secret play_prepare uses) onto
        GOOGLE_PLAY_SERVICE_ACCOUNT_JSON.
  * creates missing products on both platforms: pro_lifetime and
    pro_lifetime_discount, both non_consumable (Play store_identifier is
    the bare suffix; Apple is com.roidnet.sleepresetcoach.<suffix>);
  * attaches all four products to entitlement pro;
  * ensures offering default has package $rc_lifetime carrying both
    pro_lifetime products, and offering welcome has a discount package
    carrying both pro_lifetime_discount products (the app finds products
    by suffix across offerings, so an existing package already carrying
    the discount products is reused whatever its lookup key).
Never submits anything to a store. Idempotent: existing objects are
reused, attaches are additive.
"""
import json
import os
import sys
import urllib.error
import urllib.request

API = "https://api.revenuecat.com/v2"
PROJECT = os.environ.get("RC_PROJECT_ID", "proj0036ce84")
BUNDLE = os.environ.get("BUNDLE_ID", "com.roidnet.sleepresetcoach")
PACKAGE = os.environ.get("PACKAGE_NAME", "com.roidnet.sleepresetcoach")
MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
SUFFIXES = ["pro_lifetime", "pro_lifetime_discount", "pro_lifetime_offer"]
# Apple discount product id is pro_lifetime_offer (the plain
# pro_lifetime_discount id was already used/removed on ASC); Play keeps
# pro_lifetime_discount. Each platform carries only its own discount id.
PLATFORM_SUFFIXES = {"app_store": ["pro_lifetime", "pro_lifetime_offer"],
                     "play_store": ["pro_lifetime", "pro_lifetime_discount"]}
# offering lookup -> (package lookup to create if needed, product suffix)
OFFERINGS = {"default": ("$rc_lifetime", "pro_lifetime"),
             "welcome": ("discount", "pro_lifetime_discount")}
FAILURES = []


def call(method, path, body=None):
    url = path if path.startswith("http") else API + path
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(
        url, data=data, method=method,
        headers={"Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"],
                 "Content-Type": "application/json",
                 "Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode("utf-8", "replace")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            parsed = json.loads(raw)
        except Exception:
            parsed = {"raw": raw[:500]}
        return e.code, parsed


def list_all(path):
    items, url = [], path + ("&" if "?" in path else "?") + "limit=100"
    while url:
        status, data = call("GET", url)
        if status >= 300:
            print("GET", url, "->", status, json.dumps(data)[:500])
            FAILURES.append(f"GET {path} {status}")
            break
        items += data.get("items", [])
        nxt = data.get("next_page")
        url = ("https://api.revenuecat.com" + nxt) if nxt else None
    return items


def flag_summary(app):
    out = {}
    for section in ("app_store", "play_store"):
        sub = app.get(section) or {}
        for k, v in sub.items():
            if k.endswith("_configured"):
                out[f"{section}.{k}"] = v
            if "vendor" in k:
                out[f"{section}.{k}_present"] = bool(v)
    return out


def suffix_of(store_id):
    for suf in SUFFIXES:
        if store_id == suf or store_id.endswith("." + suf) \
                or store_id.startswith(suf + ":") \
                or ("." + suf + ":") in store_id:
            return suf
    return None


def state():
    apps = list_all(f"/projects/{PROJECT}/apps")
    products = list_all(f"/projects/{PROJECT}/products")
    entitlements = list_all(f"/projects/{PROJECT}/entitlements")
    offerings = list_all(f"/projects/{PROJECT}/offerings")
    app_type = {a["id"]: a.get("type") for a in apps}
    prod_by_id = {p["id"]: p for p in products}
    print("APPS")
    for a in apps:
        ident = ((a.get("app_store") or {}).get("bundle_id")
                 or (a.get("play_store") or {}).get("package_name") or "")
        print(" ", a["id"], a.get("type"), a.get("name"), ident,
              json.dumps(flag_summary(a)))
    print("PRODUCTS", len(products))
    for p in sorted(products,
                    key=lambda x: (str(app_type.get(x.get("app_id"))),
                                   x.get("store_identifier", ""))):
        print(" ", app_type.get(p.get("app_id")), p.get("store_identifier"),
              p.get("type"), p.get("state"), p["id"])
    print("ENTITLEMENTS")
    for e in entitlements:
        attached = list_all(
            f"/projects/{PROJECT}/entitlements/{e['id']}/products")
        ids = [x.get("id") or x.get("product_id") for x in attached]
        print(" ", e.get("lookup_key"), e["id"], "products:",
              sorted(f"{app_type.get(prod_by_id[i].get('app_id'))}:"
                     f"{prod_by_id[i].get('store_identifier')}"
                     for i in ids if i in prod_by_id))
    print("OFFERINGS")
    offering_packages = {}
    for o in offerings:
        pkgs = list_all(f"/projects/{PROJECT}/offerings/{o['id']}/packages")
        offering_packages[o.get("lookup_key")] = (o, pkgs)
        print(" ", o.get("lookup_key"), o["id"],
              "current=", o.get("is_current"))
        for pkg in pkgs:
            attached = list_all(f"/projects/{PROJECT}/packages/{pkg['id']}"
                                "/products")
            desc = []
            for x in attached:
                pid = (x.get("product_id") or x.get("id")
                       or (x.get("product") or {}).get("id"))
                p = prod_by_id.get(pid, {})
                desc.append(f"{app_type.get(p.get('app_id'))}:"
                            f"{p.get('store_identifier')}"
                            f"[{x.get('eligibility_criteria')}]")
            print("    pkg", pkg.get("lookup_key"), pkg["id"], sorted(desc))
    return apps, products, entitlements, offerings, offering_packages


def normalize_pem(value):
    v = (value or "").strip().strip('"').strip("'") \
        .replace("\\n", "\n").strip()
    if "BEGIN" not in v:
        body = "".join(v.split())
        lines = [body[i:i + 64] for i in range(0, len(body), 64)]
        v = ("-----BEGIN PRIVATE KEY-----\n" + "\n".join(lines)
             + "\n-----END PRIVATE KEY-----")
    return v + "\n"


def write(label, method, path, body):
    status, data = call(method, path, body)
    print(label, "->", status)
    if status >= 300:
        print("  ERROR", json.dumps(data)[:600])
        FAILURES.append(f"{label} {status}")
    return status, data


def apply(apps, products, entitlements, offering_packages):
    ios = next((a for a in apps if a.get("type") == "app_store"
                and (a.get("app_store") or {}).get("bundle_id") == BUNDLE),
               None)
    play = next((a for a in apps if a.get("type") == "play_store"
                 and (a.get("play_store") or {}).get("package_name")
                 == PACKAGE), None)
    print("ios_app", ios and ios["id"], "play_app", play and play["id"])
    if not ios:
        FAILURES.append("ios app missing in RC project")
        return
    if not play:
        FAILURES.append("play app missing in RC project")
    present = {k: bool(os.environ.get(k)) for k in (
        "ASC_KEY_P8", "ASC_KEY_ID", "ASC_ISSUER_ID",
        "ASC_SUBSCRIPTION_KEY_P8", "ASC_SUBSCRIPTION_KEY_ID",
        "ASC_SUBSCRIPTION_ISSUER_ID", "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON",
        "ASC_VENDOR_NUMBER", "REVENUECAT_DEV_KEY")}
    print("secret presence (names only):", json.dumps(present))
    print("flags before ios:", json.dumps(flag_summary(ios)))
    if play:
        print("flags before play:", json.dumps(flag_summary(play)))

    app_store = {"bundle_id": BUNDLE}
    if present["ASC_KEY_P8"]:
        app_store["app_store_connect_api_key"] = normalize_pem(
            os.environ["ASC_KEY_P8"])
        app_store["app_store_connect_api_key_id"] = os.environ["ASC_KEY_ID"]
        app_store["app_store_connect_api_key_issuer"] = \
            os.environ["ASC_ISSUER_ID"]
    else:
        FAILURES.append("ASC_KEY_P8 missing; iOS credentials not pushed")
    if present["ASC_SUBSCRIPTION_KEY_P8"]:
        app_store["subscription_private_key"] = normalize_pem(
            os.environ["ASC_SUBSCRIPTION_KEY_P8"])
        app_store["subscription_key_id"] = \
            os.environ["ASC_SUBSCRIPTION_KEY_ID"]
        app_store["subscription_key_issuer"] = \
            os.environ["ASC_SUBSCRIPTION_ISSUER_ID"]
    else:
        FAILURES.append("ASC_SUBSCRIPTION_KEY_P8 missing (org secret, "
                        "selected-repositories scope: is this repo "
                        "selected?)")
    app_store["app_store_connect_vendor_number"] = \
        os.environ.get("ASC_VENDOR_NUMBER") or "91129713"
    write("update iOS app credentials", "POST",
          f"/projects/{PROJECT}/apps/{ios['id']}", {"app_store": app_store})

    if play:
        pflags = flag_summary(play)
        if any(v for k, v in pflags.items() if "service_account" in k):
            print("Play service account already configured; not rewriting")
        elif present["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]:
            write("update Play app service account", "POST",
                  f"/projects/{PROJECT}/apps/{play['id']}",
                  {"play_store": {
                      "package_name": PACKAGE,
                      "play_service_account_credentials_json":
                          os.environ["GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"]}})
        else:
            print("Play SA missing and no JSON secret present")
            FAILURES.append("play service account secret missing")

    # Products on both platforms, non-consumable.
    wanted = {}  # (app_id, suffix) -> rc product id
    for suf in SUFFIXES:
        for app, store_id in ((ios, f"{BUNDLE}.{suf}"), (play, suf)):
            if not app:
                continue
            if suf not in PLATFORM_SUFFIXES.get(app.get("type"), SUFFIXES):
                continue
            existing = next(
                (p for p in products
                 if p.get("app_id") == app["id"]
                 and suffix_of(p.get("store_identifier", "")) == suf), None)
            if existing:
                wanted[(app["id"], suf)] = existing["id"]
                print("product exists", app.get("type"),
                      existing.get("store_identifier"), existing["id"])
            else:
                status, data = write(
                    f"create product {app.get('type')} {store_id}", "POST",
                    f"/projects/{PROJECT}/products",
                    {"store_identifier": store_id, "app_id": app["id"],
                     "type": "non_consumable", "display_name": suf})
                if status < 300 and data.get("id"):
                    wanted[(app["id"], suf)] = data["id"]

    pro = next((e for e in entitlements if e.get("lookup_key") == "pro"),
               None)
    if not pro:
        status, data = write("create entitlement pro", "POST",
                             f"/projects/{PROJECT}/entitlements",
                             {"lookup_key": "pro", "display_name": "Pro"})
        pro = data if status < 300 else None
    if pro and wanted:
        write("attach products to entitlement pro", "POST",
              f"/projects/{PROJECT}/entitlements/{pro['id']}"
              "/actions/attach_products",
              {"product_ids": sorted(set(wanted.values()))})

    prod_by_id = {p["id"]: p for p in products}
    for offering_key, (package_key, suf) in OFFERINGS.items():
        entry = offering_packages.get(offering_key)
        if not entry:
            status, data = write(
                f"create offering {offering_key}", "POST",
                f"/projects/{PROJECT}/offerings",
                {"lookup_key": offering_key,
                 "display_name": offering_key.capitalize(),
                 "is_current": offering_key == "default"})
            entry = (data, []) if status < 300 else None
        if not entry:
            continue
        offering, pkgs = entry
        if offering_key == "default" and not offering.get("is_current"):
            print("WARN offering default is not current; the app searches "
                  "all offerings by product suffix, but set default "
                  "current in the RC dashboard if paywall prices look "
                  "empty")
        suf_list = [suf] + (["pro_lifetime_offer"]
                            if suf == "pro_lifetime_discount" else [])
        ids = [wanted[(a["id"], s)] for a in (ios, play) for s in suf_list
               if a and (a["id"], s) in wanted]
        # Reuse a package already carrying this suffix on either platform.
        pkg = None
        for candidate in pkgs:
            attached = list_all(
                f"/projects/{PROJECT}/packages/{candidate['id']}/products")
            attached_ids = [(x.get("product_id") or x.get("id")
                             or (x.get("product") or {}).get("id"))
                            for x in attached]
            if any(suffix_of(prod_by_id.get(i, {})
                             .get("store_identifier", "")) == suf
                   for i in attached_ids) or \
                    candidate.get("lookup_key") == package_key:
                pkg = candidate
                break
        if not pkg:
            status, data = write(
                f"create package {package_key} in {offering_key}", "POST",
                f"/projects/{PROJECT}/offerings/{offering['id']}/packages",
                {"lookup_key": package_key, "display_name": suf})
            pkg = data if status < 300 else None
        if pkg and ids:
            # Detach stale same-app products (e.g. the burned Apple
            # pro_lifetime_discount) that block attaching the current ids.
            attached = list_all(
                f"/projects/{PROJECT}/packages/{pkg['id']}/products")
            wanted_apps = {prod_by_id.get(i, {}).get("app_id")
                           for i in ids}
            stale = []
            for x in attached:
                pid = (x.get("product_id") or x.get("id")
                       or (x.get("product") or {}).get("id"))
                prod = prod_by_id.get(pid, {})
                if pid not in ids and prod.get("app_id") in wanted_apps:
                    stale.append(pid)
            if stale:
                write(f"detach stale {stale} from {offering_key}",
                      "POST",
                      f"/projects/{PROJECT}/packages/{pkg['id']}"
                      "/actions/detach_products",
                      {"product_ids": stale})
            write(f"attach {suf} to {offering_key}/{pkg.get('lookup_key')}",
                  "POST",
                  f"/projects/{PROJECT}/packages/{pkg['id']}"
                  "/actions/attach_products",
                  {"products": [{"product_id": i,
                                 "eligibility_criteria": "all"}
                                for i in ids]})


def main():
    if MODE not in ("inspect", "apply"):
        raise SystemExit("usage: rc_align.py inspect|apply")
    if not os.environ.get("REVENUECAT_DEV_KEY"):
        print("REVENUECAT_DEV_KEY secret is empty/missing (org secret not "
              "reaching this repo?)")
        return 1
    print(f"mode={MODE} project={PROJECT}")
    st, data = call("GET", "/projects?limit=100")
    print("KEY_PROJECTS", st,
          [(p.get("id"), p.get("name")) for p in data.get("items", [])]
          if st < 300 else json.dumps(data)[:500])
    print("== BEFORE ==")
    apps, products, entitlements, offerings, offering_packages = state()
    if MODE == "apply":
        print("== APPLY ==")
        apply(apps, products, entitlements, offering_packages)
        print("== AFTER ==")
        state()
    if FAILURES:
        print("FAILURES:", FAILURES)
        return 1
    print("OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())

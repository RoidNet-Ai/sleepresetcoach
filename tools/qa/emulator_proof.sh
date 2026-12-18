#!/usr/bin/env bash
# Emulator proof for the sleepresetcoach release APK.
#
# Usage: tools/qa/emulator_proof.sh <apk-path> [output-dir]
# Env:   STRICT_ADS=1  -> documented ad no-fill counts as FAIL instead of NOTE
#
# Drives the real first-run flow with adb + uiautomator text matching:
# launcher icon -> onboarding -> disclaimer -> paywall -> discount -> home
# (banner, rewarded entry) -> program (free lesson, interstitial at the
# natural break, native ad, lesson 29 locked + rewarded entry) -> settings
# EN/AR -> app-open on warm resume. Every step leaves a screenshot and a UI
# dump; logcat/dumpsys are saved with ad-unit and SDK keys redacted.
#
# Verdicts in <output-dir>/summary.txt:
#   PASS  proved on screen / in logcat
#   NOTE  not shown, but the reason is documented from logcat (ad no-fill,
#         store unreachable with the explicit in-app state, ...)
#   FAIL  not proved and no documented reason, or a crash
# Exit code is non-zero when any FAIL was recorded, and immediately when
# the app does not install or does not launch. Ads are never tapped; the
# rewarded entry is proved visible, not clicked.
set -u

APK="${1:?usage: emulator_proof.sh <apk-path> [output-dir]}"
OUT="${2:-proof-output}"
PKG="com.roidnet.sleepresetcoach"
STRICT_ADS="${STRICT_ADS:-0}"

mkdir -p "$OUT/screenshots" "$OUT/ui" "$OUT/logs"
SUMMARY="$OUT/summary.txt"
: > "$SUMMARY"
FAIL_COUNT=0
NOTE_COUNT=0
PASS_COUNT=0

record() { # record <PASS|NOTE|FAIL> <item> <detail>
  local status="$1" item="$2" detail="$3"
  case "$status" in
    PASS) PASS_COUNT=$((PASS_COUNT + 1)) ;;
    NOTE) NOTE_COUNT=$((NOTE_COUNT + 1)) ;;
    FAIL) FAIL_COUNT=$((FAIL_COUNT + 1)) ;;
  esac
  echo "[$status] $item -- $detail" | tee -a "$SUMMARY"
}

# Ad verdicts: documented no-fill is a NOTE, or a FAIL under STRICT_ADS.
record_ad_note() { # record_ad_note <item> <detail>
  if [ "$STRICT_ADS" = "1" ]; then
    record FAIL "$1" "$2 (STRICT_ADS=1)"
  else
    record NOTE "$1" "$2"
  fi
}

redact() {
  sed -E \
    -e 's/ca-app-pub-[0-9]+[~/][0-9]+/ca-app-pub-REDACTED/g' \
    -e 's/goog_[A-Za-z0-9_-]+/goog_REDACTED/g' \
    -e 's/appl_[A-Za-z0-9_-]+/appl_REDACTED/g'
}

dump_ui() { # dump_ui <name> -> writes $OUT/ui/<name>.xml, echoes its path
  local name="$1" tries=0
  while [ "$tries" -lt 3 ]; do
    if adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 \
       && adb exec-out cat /sdcard/ui.xml > "$OUT/ui/$name.xml" 2>/dev/null \
       && [ -s "$OUT/ui/$name.xml" ]; then
      echo "$OUT/ui/$name.xml"
      return 0
    fi
    tries=$((tries + 1))
    sleep 2
  done
  echo "$OUT/ui/$name.xml"
  return 1
}

shot() { # shot <name>
  adb exec-out screencap -p > "$OUT/screenshots/$1.png" 2>/dev/null || true
  if [ ! -s "$OUT/screenshots/$1.png" ]; then
    echo "WARN: screenshot $1.png is empty"
  fi
}

# Find a node's centre by text/content-desc. Args: xml, pattern, exact|contains
node_center() {
  python3 - "$1" "$2" "$3" <<'PYEOF'
import re, sys
import xml.etree.ElementTree as ET
path, pattern, mode = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    root = ET.parse(path).getroot()
except Exception:
    sys.exit(1)
contains_hit = None
for node in root.iter('node'):
    for attr in ('text', 'content-desc'):
        value = node.get(attr) or ''
        if not value:
            continue
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
        if not m:
            continue
        x1, y1, x2, y2 = map(int, m.groups())
        centre = f"{(x1 + x2) // 2} {(y1 + y2) // 2}"
        if value == pattern:
            print(centre); sys.exit(0)
        if mode == 'contains' and pattern in value and contains_hit is None:
            contains_hit = centre
if contains_hit:
    print(contains_hit); sys.exit(0)
sys.exit(1)
PYEOF
}

node_bounds() { # node_bounds <xml> <pattern> exact -> "x1 y1 x2 y2"
  python3 - "$1" "$2" <<'PYEOF'
import re, sys
import xml.etree.ElementTree as ET
try:
    root = ET.parse(sys.argv[1]).getroot()
except Exception:
    sys.exit(1)
for node in root.iter('node'):
    if (node.get('text') or '') == sys.argv[2] or (node.get('content-desc') or '') == sys.argv[2]:
        m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
        if m:
            print(' '.join(m.groups())); sys.exit(0)
sys.exit(1)
PYEOF
}

has_text() { # has_text <xml> <pattern> exact|contains
  node_center "$1" "$2" "$3" >/dev/null 2>&1
}

wait_text() { # wait_text <pattern> <seconds> <dump-name> [exact|contains]
  local pattern="$1" seconds="$2" name="$3" mode="${4:-contains}" waited=0 xml
  while [ "$waited" -lt "$seconds" ]; do
    xml="$(dump_ui "$name")"
    if has_text "$xml" "$pattern" "$mode"; then return 0; fi
    sleep 2; waited=$((waited + 2))
  done
  return 1
}

tap_text() { # tap_text <pattern> [exact|contains] [dump-name]
  local pattern="$1" mode="${2:-exact}" name="${3:-tap}" xml centre
  xml="$(dump_ui "$name")"
  centre="$(node_center "$xml" "$pattern" "$mode")" || return 1
  # shellcheck disable=SC2086
  adb shell input tap $centre
  sleep 2
  return 0
}

screen_size() {
  adb shell wm size | tr -d '\r' | grep -oE '[0-9]+x[0-9]+' | tail -1
}
swipe_up() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h * 3 / 4)) $((w / 2)) $((h / 4)) 350
  sleep 1
}
swipe_down() {
  local size w h
  size="$(screen_size)"; w="${size%x*}"; h="${size#*x}"
  adb shell input swipe $((w / 2)) $((h / 4)) $((w / 2)) $((h * 3 / 4)) 350
  sleep 1
}

scroll_until_text() { # scroll_until_text <pattern> <max-swipes> <dump-name> [exact|contains]
  local pattern="$1" max="$2" name="$3" mode="${4:-exact}" i=0 xml
  while [ "$i" -le "$max" ]; do
    xml="$(dump_ui "$name")"
    if has_text "$xml" "$pattern" "$mode"; then return 0; fi
    swipe_up; i=$((i + 1))
  done
  return 1
}

focus_line() {
  adb shell dumpsys window windows 2>/dev/null | tr -d '\r' \
    | grep -E 'mCurrentFocus|mFocusedApp' | head -2
}
app_in_focus() { focus_line | grep -q "$PKG"; }
ad_in_focus() { focus_line | grep -qiE 'ads|adactivity'; }

logcat_raw() { adb logcat -d 2>/dev/null | tr -d '\r'; }
ads_log() { logcat_raw | grep -E 'AdsInit' | redact; }
save_logcat() { # save_logcat <name>
  logcat_raw | redact > "$OUT/logs/logcat-$1.txt"
  ads_log > "$OUT/logs/ads-$1.txt" || true
}
fatal_found() {
  logcat_raw | grep -E 'FATAL EXCEPTION|Fatal signal' | grep -q "$PKG" \
    || logcat_raw | grep -q 'FATAL EXCEPTION'
}

dismiss_fullscreen_ad() {
  local xml
  xml="$(dump_ui ad-dismiss)"
  if has_text "$xml" "Close" contains; then
    tap_text "Close" contains ad-dismiss || true
  else
    adb shell input keyevent 4
  fi
  sleep 3
}

# UMP consent form (EEA/UK only; en-US emulator normally never sees it).
maybe_dismiss_consent() {
  local xml
  xml="$(dump_ui consent-check)"
  if has_text "$xml" "Do not consent" contains || has_text "$xml" "Manage options" contains; then
    shot consent-form
    echo "UMP consent form shown; tapping Consent for the proof run."
    tap_text "Consent" exact consent-check || tap_text "Do not consent" contains consent-check || true
    sleep 3
    record NOTE ump_consent "consent form appeared and was answered (screenshots/consent-form.png)"
    return 0
  fi
  return 1
}

echo "=== sleepresetcoach emulator proof ===" | tee -a "$SUMMARY"
echo "APK: $APK  STRICT_ADS=$STRICT_ADS" | tee -a "$SUMMARY"

# ---------------------------------------------------------------- preflight
adb wait-for-device
{
  echo "model=$(adb shell getprop ro.product.model | tr -d '\r')"
  echo "android=$(adb shell getprop ro.build.version.release | tr -d '\r') api=$(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "size=$(screen_size) density=$(adb shell wm density | tr -d '\r')"
} > "$OUT/logs/device.txt"
cat "$OUT/logs/device.txt"

adb uninstall "$PKG" >/dev/null 2>&1 || true
if adb install "$APK" 2>&1 | tee "$OUT/logs/install.txt" | grep -q Success; then
  record PASS clean_install "adb install Success on a clean device"
else
  record FAIL clean_install "adb install failed; see logs/install.txt"
  save_logcat install-failure
  echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
  exit 1
fi
adb shell dumpsys package "$PKG" | tr -d '\r' > "$OUT/logs/dumpsys-package.txt"
grep -E 'versionName|versionCode|firstInstallTime' "$OUT/logs/dumpsys-package.txt" | head -4 || true

# ------------------------------------------------------------- launcher icon
adb shell input keyevent 3   # HOME
sleep 3
shot 01-launcher
xml="$(dump_ui 01-launcher)"
if ! has_text "$xml" "Sleep Reset" exact; then
  swipe_up   # open the app drawer
  sleep 2
  shot 01b-launcher-drawer
  xml="$(dump_ui 01b-launcher-drawer)"
fi
if has_text "$xml" "Sleep Reset" exact; then
  record PASS launcher_icon "launcher label 'Sleep Reset' found (icon beside it: screenshots/01*.png; distinctness is a visual check)"
  adb shell logcat -c
  tap_text "Sleep Reset" exact 01-launcher || adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
else
  record FAIL launcher_icon "label 'Sleep Reset' not found on launcher/drawer (screenshots/01*.png)"
  adb shell logcat -c
  adb shell am start -n "$PKG/.MainActivity" >/dev/null 2>&1
fi

# ------------------------------------------------------------------- launch
if wait_text "Sleep can be rebuilt" 60 02-onboarding-welcome contains; then
  shot 02-onboarding-welcome
  if adb shell pidof "$PKG" >/dev/null 2>&1 && app_in_focus; then
    record PASS launch "process alive, app in focus, onboarding welcome shown"
  else
    record FAIL launch "onboarding text seen but pid/focus check failed: $(focus_line)"
  fi
  record PASS onboarding_welcome "'Sleep can be rebuilt' shown (screenshots/02-onboarding-welcome.png)"
else
  shot 02-launch-failure
  save_logcat launch-failure
  record FAIL launch "onboarding never appeared in 60s; focus: $(focus_line); see logs/logcat-launch-failure.txt"
  echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
  exit 1
fi
if fatal_found; then
  record FAIL no_fatal_at_launch "FATAL in logcat after launch"
else
  record PASS no_fatal_at_launch "no FATAL EXCEPTION / Fatal signal in logcat"
fi

# --------------------------------------------------------------- onboarding
tap_text "Continue" exact 02-onboarding-welcome || true
if wait_text "Four questions" 15 03-onboarding-intake contains; then
  shot 03-onboarding-intake
  record PASS onboarding_intake "'Four questions' step shown"
else
  shot 03-onboarding-intake-failure
  record FAIL onboarding_intake "intake step not reached"
fi
tap_text "See my window" exact 03-onboarding-intake || true
if wait_text "Your first sleep window" 15 04-onboarding-result contains; then
  shot 04-onboarding-result
  record PASS onboarding_result "first sleep window shown"
else
  shot 04-onboarding-result-failure
  record FAIL onboarding_result "window result not reached"
fi
tap_text "Start the program" exact 04-onboarding-result || true

# --------------------------------------------------------------- disclaimer
if wait_text "Before you start" 20 05-disclaimer contains; then
  shot 05-disclaimer
  record PASS disclaimer "health note shown before the programme"
else
  maybe_dismiss_consent || true
  shot 05-disclaimer-failure
  record FAIL disclaimer "'Before you start' not shown after onboarding"
fi
if scroll_until_text "I understand" 6 05-disclaimer exact; then
  tap_text "I understand" exact 05-disclaimer || true
else
  record FAIL disclaimer_accept "'I understand' button not found"
fi
sleep 3
maybe_dismiss_consent || true

# ------------------------------------------------------------------ paywall
paywall_price_or_state() { # echoes price|store-error|loading|none ; $1=dump name
  local xml waited=0
  while [ "$waited" -lt 30 ]; do
    xml="$(dump_ui "$1")"
    if grep -qE 'text="[^"]*(Unlock once|Unlock at this price)[^"]*[0-9][^"]*"' "$xml"; then
      echo price; return 0
    fi
    if has_text "$xml" "The store is not reachable" contains; then
      echo store-error; return 0
    fi
    sleep 3; waited=$((waited + 3))
  done
  xml="$(dump_ui "$1")"
  if has_text "$xml" "Loading the store" contains; then echo loading; else echo none; fi
}

if wait_text "Unlock the whole program" 30 06-paywall contains; then
  shot 06-paywall
  state="$(paywall_price_or_state 06-paywall)"
  shot 06-paywall-priced
  case "$state" in
    price)       record PASS paywall "paywall after onboarding with a real store price on the CTA" ;;
    store-error) record NOTE paywall "paywall after onboarding; explicit in-app store-unreachable state (no price on this emulator/store)" ;;
    loading)     record FAIL paywall "paywall stuck on 'Loading the store...' for 30s" ;;
    *)           record FAIL paywall "paywall shown with neither a price nor an explicit store state" ;;
  esac
else
  maybe_dismiss_consent || true
  shot 06-paywall-failure
  record FAIL paywall "paywall not shown after disclaimer"
fi

# Closing the first paywall must open the discount offer.
scroll_until_text "Not now" 4 06-paywall exact || true
tap_text "Not now" exact 06-paywall || adb shell input keyevent 4
if wait_text "One smaller price, same unlock" 20 07-paywall-discount contains; then
  shot 07-paywall-discount
  state="$(paywall_price_or_state 07-paywall-discount)"
  shot 07-paywall-discount-priced
  case "$state" in
    price)       record PASS paywall_discount "closing paywall opened the discount offer with a real price" ;;
    store-error) record NOTE paywall_discount "discount offer opened; explicit store-unreachable state instead of a price" ;;
    loading)     record FAIL paywall_discount "discount offer stuck loading the store" ;;
    *)           record FAIL paywall_discount "discount offer shown with neither price nor explicit store state" ;;
  esac
else
  shot 07-paywall-discount-failure
  record FAIL paywall_discount "closing the first paywall did not open the discount offer"
fi
scroll_until_text "Not now" 4 07-paywall-discount exact || true
tap_text "Not now" exact 07-paywall-discount || adb shell input keyevent 4
sleep 3
maybe_dismiss_consent || true

# --------------------------------------------------------------------- home
if wait_text "Your sleep window" 30 08-home contains; then
  shot 08-home
  record PASS home "home (Tonight) reached after paywall flow, sleep window shown"
else
  shot 08-home-failure
  record FAIL home "home not reached after closing the discount offer"
fi

# Banner: above the bottom bar when filled; collapsed + documented when not.
banner_done=0
waited=0
while [ "$waited" -lt 45 ]; do
  xml="$(dump_ui 08-home-banner)"
  if has_text "$xml" "banner-ad" exact; then
    banner_bounds="$(node_bounds "$xml" "banner-ad")"
    tab_bounds="$(node_bounds "$xml" "Tonight" || echo '')"
    shot 08-home-banner
    if [ -n "$tab_bounds" ]; then
      banner_bottom="$(echo "$banner_bounds" | awk '{print $4}')"
      tab_top="$(echo "$tab_bounds" | awk '{print $2}')"
      if [ "$banner_bottom" -le "$tab_top" ]; then
        record PASS banner "banner filled and above the bottom bar (banner bottom=$banner_bottom, tab top=$tab_top; screenshots/08-home-banner.png)"
      else
        record FAIL banner "banner overlaps the bottom bar (banner bottom=$banner_bottom, tab top=$tab_top)"
      fi
    else
      record PASS banner "banner filled (semantics 'banner-ad' bounds $banner_bounds; screenshots/08-home-banner.png)"
    fi
    banner_done=1
    break
  fi
  if ads_log | grep -qE 'AdsInit: (unconfigured|consentDenied|initFailed)'; then
    break   # ads path is off; no fill is coming, verdict below from the log
  fi
  # A banner load failure retries once after 30s, so keep polling for fill.
  sleep 5; waited=$((waited + 5))
done
if [ "$banner_done" = "0" ]; then
  shot 08-home-banner-absent
  banner_line="$(ads_log | grep -E 'banner' | tail -1)"
  ads_state="$(ads_log | grep -E 'AdsInit: (ready|unconfigured|consentDenied|consentFailed|initFailed)' | tail -1)"
  if [ -n "$banner_line" ] || [ -n "$ads_state" ]; then
    record_ad_note banner "no banner on screen and no empty placeholder (collapsed); logcat: ${banner_line:-$ads_state}"
  else
    record FAIL banner "no banner and no AdsInit/banner log line at all (silent ads path)"
  fi
fi

# Rewarded entry on home, before the free lessons run out.
if scroll_until_text "Watch an ad, open lesson 29" 8 08-home-rewarded exact; then
  shot 08-home-rewarded
  record PASS rewarded_entry_home "'Watch an ad, open lesson 29' visible on home (not tapped)"
else
  shot 08-home-rewarded-failure
  record FAIL rewarded_entry_home "rewarded entry for lesson 29 not found on home"
fi

# ------------------------------------------------------------------ program
tap_text "Program" exact 08-home-rewarded || true
sleep 2
xml="$(dump_ui 09-program-help)"
if has_text "$xml" "How the program works" contains && has_text "$xml" "Got it" exact; then
  shot 09-program-help
  tap_text "Got it" exact 09-program-help || true
  record PASS program_help "first-entry help dialog shown and dismissed with 'Got it'"
fi
if wait_text "The program" 20 09-program contains; then
  shot 09-program
  xml="$(dump_ui 09-program)"
  if has_text "$xml" "28 of 78 lessons free" exact; then
    record PASS program_free_count "'28 of 78 lessons free' shown (35% free tier)"
  else
    record NOTE program_free_count "program shown; free-count line not in first dump (see ui/09-program.xml)"
  fi
else
  shot 09-program-failure
  record FAIL program "program tab did not open"
fi

# Free lesson opens; finishing it is the interstitial natural break.
if scroll_until_text "Lesson 1" 6 10-program-lesson1 exact; then
  tap_text "Lesson 1" exact 10-program-lesson1 || true
  if wait_text "Step 1 of" 20 10-lesson1 contains; then
    shot 10-lesson1
    record PASS free_lesson "lesson 1 opens with its steps (screenshots/10-lesson1.png)"
  else
    shot 10-lesson1-failure
    record FAIL free_lesson "lesson 1 did not open"
  fi
else
  record FAIL free_lesson "'Lesson 1' row not found in program"
fi

interstitial_before="$(ads_log | grep -c 'interstitial showing' || true)"
if scroll_until_text "Mark as read" 10 10-lesson1-done exact; then
  tap_text "Mark as read" exact 10-lesson1-done || true
  sleep 8
  shot 11-after-lesson
  interstitial_after="$(ads_log | grep -c 'interstitial showing' || true)"
  if [ "$interstitial_after" -gt "$interstitial_before" ] || ad_in_focus; then
    record PASS interstitial "interstitial shown at the finished-lesson break (screenshots/11-after-lesson.png)"
    dismiss_fullscreen_ad
  else
    line="$(ads_log | grep -E 'interstitial' | tail -1)"
    if echo "$line" | grep -q 'load failed'; then
      record_ad_note interstitial "not shown at the break; documented no-fill: $line"
    elif [ -n "$line" ]; then
      record FAIL interstitial "not shown at the break although logcat says: $line"
    else
      record FAIL interstitial "not shown and no interstitial log line (silent)"
    fi
  fi
else
  record FAIL interstitial "'Mark as read' not found, natural break not exercised"
fi
# Back in the program list (mark-as-read pops the lesson; an ad dismiss too).
xml="$(dump_ui 11-back-in-program)"
if ! has_text "$xml" "The program" contains; then
  adb shell input keyevent 4
  sleep 2
  tap_text "Program" exact 11-back-in-program || true
  sleep 2
fi
# Return to the top of the program list.
for _ in 1 2 3 4 5 6; do swipe_down; done

# Native ad (after stage 2) on the way down to lesson 29, then lesson 29.
native_seen=0
lesson29_seen=0
i=0
while [ "$i" -lt 40 ]; do
  xml="$(dump_ui 12-program-scroll)"
  if [ "$native_seen" = "0" ] && has_text "$xml" "Ad" exact; then
    shot 12-native-ad
    record PASS native_ad "native ad in program list with visible 'Ad' label (screenshots/12-native-ad.png)"
    native_seen=1
  fi
  if has_text "$xml" "Lesson 29" exact; then
    lesson29_seen=1
    break
  fi
  swipe_up; i=$((i + 1))
done
if [ "$native_seen" = "0" ]; then
  # Give a late load one more chance scrolling back up through stage 2/3.
  i=0
  while [ "$i" -lt 15 ] && [ "$native_seen" = "0" ]; do
    swipe_down
    xml="$(dump_ui 12-program-scroll-up)"
    if has_text "$xml" "Ad" exact; then
      shot 12-native-ad
      record PASS native_ad "native ad in program list with visible 'Ad' label (screenshots/12-native-ad.png)"
      native_seen=1
    fi
    i=$((i + 1))
  done
fi
if [ "$native_seen" = "0" ]; then
  shot 12-native-ad-absent
  line="$(ads_log | grep -E 'native' | tail -1)"
  if echo "$line" | grep -qE 'native [0-9]+'; then
    record_ad_note native_ad "no native ad rendered (collapsed, no placeholder); documented no-fill: $line"
  elif echo "$line" | grep -q 'native loaded'; then
    record FAIL native_ad "logcat says native loaded but no labelled 'Ad' card found in the list"
  elif [ -n "$line" ]; then
    record_ad_note native_ad "no native ad rendered; logcat: $line"
  else
    record FAIL native_ad "no native ad and no native log line (silent)"
  fi
fi

# The native-ad search may have scrolled away from lesson 29; re-find it.
if scroll_until_text "Lesson 29" 25 13-program-lesson29 exact; then
  lesson29_seen=1
else
  lesson29_seen=0
fi
if [ "$lesson29_seen" = "1" ]; then
  tap_text "Lesson 29" exact 12-program-scroll || tap_text "Lesson 29" exact 13-program-lesson29 || true
  if wait_text "Watch one ad to open lesson 29" 20 13-lesson29-locked contains; then
    shot 13-lesson29-locked
    xml="$(dump_ui 13-lesson29-locked)"
    if has_text "$xml" "Locked" exact && has_text "$xml" "Watch an ad, open lesson 29" exact; then
      record PASS lesson29_locked "lesson 29 locked; rewarded entry 'Watch an ad, open lesson 29' visible (not tapped)"
    else
      record FAIL lesson29_locked "unlock sheet shown but Locked/rewarded button text missing (ui/13-lesson29-locked.xml)"
    fi
  else
    shot 13-lesson29-failure
    record FAIL lesson29_locked "tapping lesson 29 did not show the locked/rewarded sheet"
  fi
  adb shell input keyevent 4   # dismiss sheet
  sleep 2
else
  record FAIL lesson29_locked "'Lesson 29' row not found after scrolling the program"
fi

# ----------------------------------------------------------------- settings
tap_text "Settings" exact 13-lesson29-locked || true
if wait_text "Language" 20 14-settings-en contains; then
  shot 14-settings-en
  record PASS settings "settings open in English (Language/Appearance sections)"
else
  shot 14-settings-failure
  record FAIL settings "settings did not open"
fi
if tap_text "العربية" exact 14-settings-en; then
  if wait_text "الإعدادات" 20 15-settings-ar contains; then
    shot 15-settings-ar
    record PASS arabic_ui "switching to العربية renders Arabic settings (screenshots/15-settings-ar.png)"
  else
    shot 15-settings-ar-failure
    record FAIL arabic_ui "Arabic settings title not shown after switching language"
  fi
else
  record FAIL arabic_ui "'العربية' language choice not found in settings"
fi
if tap_text "English" exact 15-settings-ar; then
  if wait_text "Settings" 20 16-settings-en-again exact; then
    shot 16-settings-en-again
    record PASS english_ui "switching back to English renders English settings"
  else
    record FAIL english_ui "English settings not shown after switching back"
  fi
else
  record FAIL english_ui "'English' language choice not found"
fi

# ----------------------------------------------------------------- app-open
tap_text "Tonight" exact 16-settings-en-again || true
sleep 2
appopen_before="$(ads_log | grep -c 'appOpen showing' || true)"
adb shell input keyevent 3   # HOME: app goes to background
echo "Backgrounded for 20s (app-open threshold is 15s)..."
sleep 20
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 10
shot 17-appopen-return
appopen_after="$(ads_log | grep -c 'appOpen showing' || true)"
if [ "$appopen_after" -gt "$appopen_before" ] || ad_in_focus; then
  record PASS app_open "app-open ad shown on warm resume after 20s background (screenshots/17-appopen-return.png)"
  dismiss_fullscreen_ad
else
  line="$(ads_log | grep -E 'appOpen' | tail -1)"
  if echo "$line" | grep -q 'load failed'; then
    record_ad_note app_open "not shown on warm resume; documented no-fill: $line"
  elif echo "$line" | grep -q 'appOpen loaded'; then
    record FAIL app_open "appOpen was loaded but not shown on warm resume (cooldown/blocked route? see logs)"
  elif [ -n "$line" ]; then
    record_ad_note app_open "not shown on warm resume; logcat: $line"
  else
    record FAIL app_open "not shown and no appOpen log line (silent)"
  fi
fi

# -------------------------------------------------------------------- final
sleep 2
shot 18-final
focus_line > "$OUT/logs/focus-final.txt" || true
adb shell dumpsys activity activities 2>/dev/null | tr -d '\r' \
  | grep -E 'topResumedActivity|ResumedActivity' | head -3 > "$OUT/logs/dumpsys-activity.txt" || true
save_logcat final
if adb shell pidof "$PKG" >/dev/null 2>&1; then
  record PASS process_alive_final "app process still alive at the end of the run"
else
  record FAIL process_alive_final "app process gone at the end of the run"
fi
if fatal_found; then
  record FAIL no_fatal_final "FATAL EXCEPTION / Fatal signal in logcat (logs/logcat-final.txt)"
else
  record PASS no_fatal_final "no FATAL in the whole run's logcat"
fi
if logcat_raw | grep -q "ANR in $PKG"; then
  record FAIL no_anr "ANR reported for $PKG in logcat"
else
  record PASS no_anr "no ANR for $PKG in logcat"
fi

echo "SUMMARY pass=$PASS_COUNT note=$NOTE_COUNT fail=$FAIL_COUNT" | tee -a "$SUMMARY"
if [ "$FAIL_COUNT" -gt 0 ]; then
  echo "EMULATOR_PROOF=FAIL"
  exit 1
fi
echo "EMULATOR_PROOF=PASS (notes=$NOTE_COUNT)"
exit 0

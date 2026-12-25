# POLISH SPRINT SESSION REPORT — 04 Oct 2026 (early hours)
**Scope:** Full SEVA polish sprint per `SEVA_UI_MOTION_AND_FAILURE_FLOWS_BLUEPRINT.md` — motion, drawer, real on-device CV, failure-declaration flows, honest audit.
**Status:** ✅ ALL BUILT, ALL 37 TESTS PASS, INSTALLED + VERIFIED END-TO-END ON THE EMULATOR.

---

## 1. WHAT WAS BUILT

### Motion foundation (Apple-level smoothness)
- **`widgets/motion.dart`** (NEW): StaggeredEntrance (per-index slide+fade), PressScale (3% scale + haptic click), CountUpText, ShimmerBox (skeletons), VerdictPop (elastic check/cross + haptic), ShakeOnError (form error shake + heavy haptic)
- **Theme**: Cupertino slide page transitions on Android (iOS-feel navigation) + floating snackbar theme
- **InstitutionalButton**: press-scale, animated opacity for disabled, AnimatedSwitcher morph for loading spinner

### Navigation drawer (replaces the white 3-dot dropdown)
- **`widgets/app_drawer.dart`** (NEW): 308px drawer sliding from the right — navy profile header (gold underline, role chip, district, ID), FIELD WORK / COMPLIANCE CONSOLES / SYSTEM sections, staggered item entrance, press-scale rows, chevrons, logout with confirmation bottom sheet
- **ThreeDotMenu** → now just opens the drawer (kept the name; all pages work unchanged)

### Login & Register pages (animated)
- Staggered entrance on every block (badge → GOI → title → ministry → form card → register link)
- Breathing shield badge (subtle 2.4s pulse loop)
- Error shake + AnimatedSize error banner + error icon
- Password visibility toggle, gold-underline section headers, soft navy shadows
- Register: animated role selector cards (AnimatedContainer), staggered fields, error shake

### REAL on-device CV (the big honesty fix — replaces the filename stubs)
- **`object_detection_service.dart` (REWRITTEN)**: REAL YOLOv8n TFLite via `tflite_flutter` — letterbox 640/pad 114, XNNPACK delegate (4 threads), [1,8,8400] decode, class-wise NMS in Dart. NO filename heuristics, NO hardcoded boxes. Same image = same result, forever.
- **`ocr_service.dart` (REWRITTEN)**: REAL ML Kit Text Recognition v2 — Latin + **Devanagari** (the enum is `devanagiri` — package typo!), anchored-regex field extraction: MRP / Net Qty / Expiry / Manufacturer / PIN / Phone / Consumer Care / Origin. **Zero fabricated fields** — observed weight starts 0.0, store price starts 0.00 (officer entry).
- **`target_element_selector.dart`**: MRP anchor→nearest-numeral logic (handles different print positions) + next-line fallback
- **`measurement_service.dart`**: **±0.30mm BORDERLINE hysteresis** — within uncertainty → "BORDERLINE: Officer review recommended" instead of hard pass/fail flip-flop

### Failure-declaration flows (the "app can now fail" fix)
- **No-package photo** → bottom sheet with guidance + RETRY/LEAVE (was a dead red error)
- **Coin not validated** → sheet: RETRY WITH ₹10 FRAMED / **CONTINUE WITHOUT CALIBRATION (MANUAL MEASUREMENT)** — uncalibrated path shows an amber **"MANUAL MEASUREMENT MODE — Calibrated Scale: NOT AVAILABLE, Officer steel-ruler entry"** card (was a fake "0.0px VERIFIED" bug — caught and fixed on-device)
- **Barcode not read** → RETRY / CONTINUE (unregistered commodity)
- **MRP not detected** → the full 3-option sheet: RETAKE / **IT'S PRINTED ON THE SIDE — CAPTURE SIDE/TOP FACE** (re-scans across ALL captured faces) / **MARK AS NOT PRINTED → Rule 6(1)(e) VIOLATION** (injects a real FAIL measurement → violations + Section 36 compounding flow automatically)

### Build system (hardened for the new plugins)
- minSdk 24→26 (tflite_flutter requires API 26+)
- Kotlin JVM-target sync block in root gradle (tflite=Java 11 vs camerax=Java 17 mixed-plugin conflict — `plugins.withId` per-module sync)
- proguard-rules.pro (NEW): ML Kit chinese/japanese/korean dontwarn + keep rules; minify wired
- pubspec: +`animations ^2.2.0`, +`flutter_animate ^4.5.0`, +`tflite_flutter ^0.12.1`, +`google_mlkit_text_recognition ^0.17.1`

---

## 2. VERIFIED ON-DEVICE (emulator, Android 9 / API 28) — evidence trail
| Check | Result |
|---|---|
| Fresh install → onboarding → animated login → home | ✅ |
| Drawer opens from 3-dot (profile header + sections + stagger) | ✅ |
| Real TFLite in app process | ✅ logcat: `tflite: Initialized TensorFlow Lite runtime` + `Created TensorFlow Lite XNNPACK delegate for CPU` |
| Real ML Kit OCR | ✅ logcat: `DynamiteModule: Selected local version of com.google.mlkit.dynamite.text.latin` + `.text.devanagari` + gocr models loading |
| Salt-back scan → ₹10 calibration + barcode | ✅ 193.3px, 0.13966 mm/px, ring 0.60, barcode 8901725016838 |
| Officer review shows REAL OCR text | ✅ Manufacturer "Mfg By: Tata Consumer Products Ltd.", PIN 700020, "1kg" — extracted from the actual photo |
| Honest officer entry | ✅ Observed weight 0.0 / Store price 0.00 (officer must type) |
| **App can FAIL** | ✅ **AUD-2026-651796: 17 Passed / 2 FAILED — Rule 11 net weight FAIL + Section 36 compounding ₹15k–25k rendered as violations** |
| Coin-not-validated sheet | ✅ (RETRY / CONTINUE WITHOUT CALIBRATION) |
| MANUAL MEASUREMENT MODE card | ✅ amber card, "NOT AVAILABLE — Officer steel-ruler entry" (bug fixed: was showing fake 0.0px VERIFIED) |
| Test suite | ✅ **37/37** (cv_pipeline_test rewritten for the real pipeline: host-side graceful degradation + geometry + anchor extraction + honest engine; widget_test uses bounded pumps for ambient animations) |

## 3. KNOWN NOTES / FOLLOW-UPS
1. **APK size 59→109MB** (TFLite + ML Kit natives + 2 script models). Fix: `flutter build apk --split-per-abi` (~55MB/ABI) or Play bundle — trivial.
2. Consumer-care phone regex missed "1800-209-1234" on this photo — refine `_findPhone` regex (officer manual entry covers it meanwhile).
3. Manufacturer shows "Mfg By:" prefix — strip the anchor prefix in `_findManufacturer` for polish.
4. `flutter_animate` added but not yet used in pages (used motion.dart instead) — either use it for the report animations or drop the dep.
5. Law-config page + audit-report section cards (statutory library redesign) — next polish pass.
6. Files are **NOT committed** — `git status` shows the full change set; commit when you're ready.
7. The old `main.dart` has no Impeller opt-out (warning in logcat is the API-28 emulator fallback — real phones use Impeller by default).

## 4. WHAT TO DO NEXT
1. **Shop photo shoot** → Colab retrain (in-scene coin + side/top faces + `side_*`/`top_*` naming) → v2 model
2. Use the new MRP-not-detected sheet in real field tests — it's the enforcement story
3. Audit-report + law-config card redesign (next sprint)
4. Supabase schema (needs your DB password or paste the SQL) → wire Realtime dashboard updates

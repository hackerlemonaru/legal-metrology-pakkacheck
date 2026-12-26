<p align="center"><img src="docs/assets/logo-full.png" width="210" alt="PakkaCheck logo"></p>

![PakkaCheck — Legal Metrology Control Room](docs/assets/banner.png)

# PakkaCheck — Legal Metrology Control Room

**One photo + a ₹10 coin = a court-ready packaged-commodity inspection.**

[![Flutter](https://img.shields.io/badge/Flutter-3.47.2-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Android%20%2B%20iOS-supported-2dd4bf)](#-mobile-app-android--ios)
[![Backend](https://img.shields.io/badge/Backend-Cloudflare%20Worker%20%2B%20KV-f38020?logo=cloudflare&logoColor=white)](infra/worker)
[![On-device AI](https://img.shields.io/badge/AI-YOLOv8n%20TFLite%20%2B%20ML%20Kit-ff6f00)](#-how-it-works)
[![Dataset](https://img.shields.io/badge/Repo-presentation%20ready-0f172a)](README.md)

Team Outliers · J.C. Bose University of Science & Technology, YMCA, Faridabad
· SIH26034 · SEVA FIRST 2026

A field officer places any ₹10 coin (fixed Ø **27.00 mm**, RBI spec) beside a
packet and takes one photo. The app converts pixels → millimetres using the
coin (`27.00 / coin_px = mm-per-px`), reads every statutory declaration
(MRP, net quantity, dates, GTIN), applies the **Legal Metrology (Packaged
Commodities) Rules 2011** automatically, and seals the result with
**SHA-256 + GPS + timestamp** into a court-ready dossier.

---

## 🎬 Demo video (79 seconds)

[![Play the PakkaCheck demo video](docs/assets/video-poster.png)](docs/demo/pakkacheck-demo.mp4)

▶ **[Play the demo video (1080p, 15 MB)](docs/demo/pakkacheck-demo.mp4)**

Real app screens, the real control-room dashboard, and our two real demo packs —
Agropure Sooji 500 g and Hari Dhan Jeera 100 g — with a real ₹10 coin. The
voiceover is in Indian English (female). The film has a score and sound design:
whoosh transitions, clicks on each field, and chimes on every confirmation.
How it was made, the full script, and how to record a new version:
[`docs/DEMO_VIDEO_GUIDE.md`](docs/DEMO_VIDEO_GUIDE.md).

### Demo packs for live field demos

The app has a pre-fed demo result for two real packs. The result appears only
after the on-device model detects and validates the ₹10 coin. If the coin is
missing, the demo pack is blocked and the app asks for a retake.

| Pack | GTIN | Where it is pre-fed |
|---|---|---|
| Agropure Sooji 500 g | `8906139071886` | Today's task list, and the Unscheduled Check preset list |
| Hari Dhan Jeera 100 g | `8908018077941` | Today's task list, and the Unscheduled Check preset list |

Generate the report, tap **Lock Evidence**, and the audit is sealed and posted to
the control-room dashboard like any normal audit.

> Photo credits: the launch film uses our own photos of the demo packs (Agropure
> Sooji 500 g and Hari Dhan Jeera 100 g) with a real ₹10 coin. The ₹10 coin
> cutout is by Numislogist, Wikimedia Commons (CC BY-SA 4.0). The earlier banner
> also uses the Tata Salt 1 kg pack photo from OpenFoodFacts (product
> `8904043901015`, CC BY-SA). See [`docs/assets/real-packet-coin.jpg`](docs/assets/real-packet-coin.jpg)
> and [`docs/assets/real-10-rupee-coin.png`](docs/assets/real-10-rupee-coin.png).

---

## ✨ What it does

| | Capability | What it means in the field |
|---|---|---|
| 🪙 | **Coin calibration** | Any ₹10 coin is a 27.00 mm ruler. No extra tools. Scale error is in pixels, not in guesses. |
| 🧠 | **On-device AI** | YOLOv8n (TFLite) finds the coin, packet and label. ML Kit OCR reads the declarations. EAN-13 barcode finds the GTIN. |
| 📷 | **Two photos** | Back of the packet (coin + barcode) and front of the packet (declarations). |
| ✍️ | **Officer review** | Every OCR value shows a confidence score. The officer confirms or corrects each field before the verdict. |
| ⚖️ | **Rule engine** | Rules 6, 7 / Table-I, 9 and 18(2) applied automatically with a **±0.30 mm guard band** → PASS · FAIL · OFFICER REVIEW. |
| 🔐 | **Tamper-evident** | Each audit is sealed with SHA-256, GPS and a timestamp, then synced with an idempotent API. |
| 📶 | **Offline-first** | Detection, OCR and rules run on the phone with zero network. The queue syncs when the network returns. |
| 📊 | **Control room** | Live dashboard with KPIs, violation triage, repeat-offender view, GPS compliance map and indicative compounding in ₹. |
| ☁️ | **Zero procurement** | The whole backend is **one Cloudflare Worker + one KV namespace**. No servers to buy. |

## 📱 Inside the app

![Real app screens: home, capture, coin verification, officer review](docs/assets/app-screens.png)

## 🔄 How it works

![Capture, calibrate, check, seal and sync](docs/assets/pipeline.png)

```text
D_ref  = 27.00 mm  (RBI ₹10 spec)
d_coin = detected coin diameter in px
scale  = 27.00 / d_coin            # mm per pixel
h_mm   = h_px × scale              # any measured letter-height
# ±0.30 mm guard band at legal limits → FAIL / OFFICER REVIEW / PASS
```

## 🧪 Real test evidence

All results below come from the files in [`cv/test_results/`](cv/test_results)
and from a real Android build. No synthetic output.

| Evidence | File | Result |
|---|---|---|
| YOLO inference on a real packet + coin photo | [`real_inference_annotated.jpg`](cv/test_results/real_inference_annotated.jpg) | Coin validated at 27.00 mm, scale 0.1397 mm/px |
| YOLO on Tata Salt, sugar and Aashirvaad packets | [`cv/test_results/`](cv/test_results) | Model runs on-device, JSON + annotated JPGs |
| ML Kit OCR on a real packet | [`real_mlkit_ocr_result.json`](cv/test_results/real_mlkit_ocr_result.json) | MRP, net quantity, manufacturer, PIN, date read |
| Real barcode decode | [`real_barcode_result.json`](cv/test_results/real_barcode_result.json) | GTIN 8901030022180 decoded |
| End-to-end field test (Android, synced to Worker) | [`docs/reports/`](docs/reports) | Report `AUD-2026-694006` · TATA SALT · NON-COMPLIANT · synced to the control room |
| Test packet photos | [`docs/test_evidence/`](docs/test_evidence) | Real labelled packets with a ₹10 coin |

## 📊 Control-room dashboard

| Dark theme | Light theme |
|---|---|
| ![Dashboard v2, dark theme](docs/assets/dashboard-v2-dark.png) | ![Dashboard v2, light theme](docs/assets/dashboard-v2-light.png) |

- **Classic dashboard (live)**: served by the Worker at
  <https://legalmetrology-control-room.renu8059r.workers.dev> from
  [`infra/worker/public/index.html`](infra/worker/public/index.html).
- **Dashboard v2** (redesign, single file): [`website/public/dashboard-v2.html`](website/public/dashboard-v2.html).
  Midnight and Pearl themes, 5 accent colours, mobile layout.
  Notes: [`website/THEME_LOGIN_REFERENCE.md`](website/THEME_LOGIN_REFERENCE.md).
- More screenshots: [`website/screenshots/`](website/screenshots) and
  [`docs/assets/`](docs/assets).
- Dashboard v2 is not deployed to the live Worker. To serve it, copy it into
  `infra/worker/public/` and deploy, or open it with a local static server.

<p>
  <img src="docs/assets/dashboard-v2-mobile.png" width="300" alt="Dashboard v2 on a phone" />
  <img src="docs/assets/dashboard-v2-login.png" width="620" alt="Dashboard v2 sign-in" />
</p>

## 🏗️ Architecture (three trust zones)

![Three trust zones: field phone, Cloudflare Worker edge, transparency layer](docs/assets/architecture.png)

1. **FIELD — officer phone**: on-device YOLO/TFLite coin and label detection,
   ML Kit OCR, coin calibration, rule engine, offline queue. Works with **zero network**.
2. **TRUSTED GOV EDGE**: serverless Worker — auth (PBKDF2), signed uploads,
   idempotent sync, hash verification, task dispatch. The KV namespace is the
   system of record.
3. **TRANSPARENCY LAYER**: sealed audit store, control-room dashboard, GPS
   compliance map, citizen verify portal, open statistics.

The full C4 diagram source is in [`diagrams/`](diagrams).

## 📲 Mobile app (Android + iOS)

- **Flutter 3.47.2** · Dart 3.13.2 · package `gov.in.legalmetrology.auditor`.
- **Android**: `cd mobile && flutter pub get && flutter build apk --release`.
  A ready APK is on the [Releases](https://github.com/hackerlemonaru/legal-metrology-pakkacheck/releases)
  tab (asset of v1.0.0). Mirror:
  [Hugging Face](https://huggingface.co/datasets/crazylemonade/packaging-auditor-apk/resolve/main/app-release.apk).
- **iOS project**: [`mobile/ios/`](mobile/ios) — bundle ID
  `gov.in.legalmetrology.auditor`, iOS 15.5+, camera / photo library / location
  permission texts in `Info.plist`.
- **On-device AI**: YOLOv8n TFLite (`mobile/assets/models/yolov8n.tflite`),
  ML Kit OCR, EAN-13 barcode.
- **Sync target**: the Cloudflare Worker `/api/audits` route (default in
  `mobile/lib/app/app_config.dart`).
- **Tests**: 37 Flutter tests in [`mobile/test/`](mobile/test) (`flutter test`).

### Get the unsigned iPhone app (IPA)

1. Push to `main` (changes under `mobile/**` trigger the build) or open
   **Actions → Build unsigned iOS IPA → Run workflow**.
2. Two jobs start in parallel on GitHub's Intel macOS runners
   (`macos-15-intel` and `macos-26-intel`). This is needed because GitHub's
   arm64 macOS pool is often full since November 2026.
3. Wait for the macOS runner to finish. Both runners have built the IPA
   successfully (33 MB each). Download the artifact
   **`PakkaCheck-unsigned-ipa-macos-15-intel`** or
   **`PakkaCheck-unsigned-ipa-macos-26-intel`** — both hold the same file.
   If both jobs end with *"not acquired by Runner"*, run the workflow again.
4. Unzip it. You get `PakkaCheck-unsigned.ipa`.
5. Sign the IPA with a free Apple ID using **Sideloadly** or **AltStore** on a PC/Mac.
6. Install on the iPhone. Turn on **Developer Mode** (iOS 16+ → Settings → Privacy & Security).
7. Free Apple ID limits: the app expires after 7 days, max 3 sideloaded apps, no push notifications.

No Apple certificate or secret is stored in this repository.

## 🗺️ Repository map

```text
AI_CONTEXT.md                 ← START HERE for an AI or new developer: full project context
README.md                     ← this file
mobile/                       ← Flutter app (Android + iOS): lib/, test/, android/, ios/, assets/
website/                      ← Dashboard v2 (single file), theme previews, screenshots, theme reference
infra/worker/                 ← Live Cloudflare Worker source (API + classic dashboard + KV + cron)
cv/                           ← CV test scripts, test images, real test results, TFLite model
docs/
  assets/                     ← Branding: banner, real pack + coin photos, pipeline, architecture, dashboard and app screens
  demo/                       ← Demo video (MP4, 79 s, 1080p, sound design)
  DEMO_VIDEO_GUIDE.md         ← Video script, timings and how to record a new version
  reports/                    ← SEVA session and research reports (personal data redacted)
  database/                   ← Supabase schema (optional legacy database)
  test_evidence/              ← Real packet photos used in tests
  legacy/                     ← Early design blueprint and Flutter stack research
decks/seva-stage1/            ← SEVA FIRST 2026 Stage-1 submission deck (pptx + pdf)
decks/civictech-theme08/      ← Theme-08 CivicTech hackathon proposal deck (pdf + python builder)
diagrams/                     ← C4 conceptual architecture (png + html source)
evidence/                     ← SEVA optional supporting-evidence bundle (zip)
legacy/detector/              ← Old browser ONNX detector demo (offline copy)
tools/                        ← python-pptx deck generator used for the Stage-1 deck
.github/workflows/            ← GitHub Actions: build the unsigned iOS IPA on macOS runners
```

## 🚀 Run it locally

**Backend (Cloudflare Worker):**

```bash
cd infra/worker
npm i -g wrangler@3
wrangler kv namespace create DB        # replace id in wrangler.toml
wrangler deploy
```

**Dashboard v2 (single file):**

```bash
cd website/public
python -m http.server 8791             # open http://127.0.0.1:8791/dashboard-v2.html
```

**Android app (emulator with local Worker):**

```bash
cd mobile
flutter pub get
flutter build apk --debug --dart-define=VPS_BASE_URL=http://10.0.2.2:8788
```

Demo accounts in the dashboards are sample data only. Rotate all keys and
passwords before any real deployment.

## 🧰 Tech stack

| Layer | Tools |
|---|---|
| App | Flutter 3.47.2 · Dart 3.13.2 · TFLite (YOLOv8n) · ML Kit OCR & barcode · geolocation |
| Backend | Cloudflare Worker · KV namespace · PBKDF2 auth · cron triggers |
| Dashboard | Single-file HTML/CSS/JS · dark and light themes · mobile layout |
| CV pipeline | Python · Ultralytics YOLOv8 · OpenCV · real test images |
| iOS build | GitHub Actions · macOS runners · unsigned IPA |
| Optional DB | Supabase (PostgreSQL) schema in `docs/database/` |

## 🔗 Links

| Component | Where |
|---|---|
| Control-room dashboard (live) | <https://legalmetrology-control-room.renu8059r.workers.dev> |
| Android APK (v1.0.0 release asset) | [Releases](https://github.com/hackerlemonaru/legal-metrology-pakkacheck/releases) · [Hugging Face mirror](https://huggingface.co/datasets/crazylemonade/packaging-auditor-apk/resolve/main/app-release.apk) |
| Demo video (79 s, 1080p) | [`docs/demo/pakkacheck-demo.mp4`](docs/demo/pakkacheck-demo.mp4) |
| AI inference Space (fallback path) | <https://crazylemonade-legal-mythology.hf.space> |
| Architecture diagram | [`diagrams/CONCEPTUAL_ARCHITECTURE.png`](diagrams/CONCEPTUAL_ARCHITECTURE.png) |

## 👥 Team Outliers

Rahul Kumar (Lead) · Aryan Singh · Himanshi Jakhar · Ajay Tewatia · Vishwanath Sharma

J.C. Bose University of Science & Technology, YMCA, Faridabad

## 📜 Key legal and standards references

Legal Metrology Act 2009 · LM (Packaged Commodities) Rules 2011
(Rules 6, 7/Table-I, 9, 18(2)) · Bharatiya Sakshya Adhiniyam 2023 §61–63 ·
RBI coin specification · GS1 GTIN · NIST FIPS 180-4 (SHA-256)

---

> ⚠️ No credentials of any kind are stored in this repository. Deployment
> secrets live outside Git. Demo accounts in the dashboards are sample data
> only. Personal contact data in old reports is redacted. Rotate all old keys
> before real use.

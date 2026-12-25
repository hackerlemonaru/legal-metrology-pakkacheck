# PakkaCheck — Legal Metrology Control Room
### Team Outliers · J.C. Bose University of Science & Technology, YMCA, Faridabad

**One photo + a ₹10 coin = a millimetre-accurate, court-proof packaged-commodity inspection.**

A field officer places any ₹10 coin (fixed Ø **27.00 mm**, RBI spec) beside a packet and takes one photo.
The app converts pixels → millimetres using the coin (`27.00 / coin_px = mm-per-px`), measures every statutory
declaration (MRP, net quantity, dates), applies the Legal Metrology (Packaged Commodities) Rules 2011 automatically,
and seals the result with SHA-256 + GPS + timestamp into a court-ready dossier.

---

## 🔗 Live infrastructure

| Component | URL |
|---|---|
| Control-room dashboard (Cloudflare Worker + KV) | https://legalmetrology-control-room.renu8059r.workers.dev |
| Android APK (130 MB) | **GitHub Release asset** (see Releases tab) · mirror: [Hugging Face](https://huggingface.co/datasets/crazylemonade/packaging-auditor-apk/resolve/main/app-release.apk) |
| Demo video (3 min) | https://huggingface.co/datasets/crazylemonade/packaging-auditor-apk/resolve/main/demo/SEVA_demo_video.mp4 |
| AI inference Space (fallback path) | https://crazylemonade-legal-mythology.hf.space |
| Architecture diagram | [`diagrams/CONCEPTUAL_ARCHITECTURE.png`](diagrams/CONCEPTUAL_ARCHITECTURE.png) |

## 📁 Repository map

```
AI_CONTEXT.md                 ← START HERE if you are an AI/new developer: full project context
mobile/                       ← Flutter app (Android + iOS): lib/, test/, android/, ios/, assets/
website/                      ← Dashboard v2 (single file), theme previews, screenshots, theme reference
infra/worker/                 ← Live Cloudflare Worker source (API + classic dashboard + KV + cron)
cv/                           ← CV test scripts, test images, real test results, TFLite model
docs/                         ← 12-point ideation dossier, portal answers, references, test log
  docs/reports/               ← SEVA session and research reports
  docs/database/              ← Supabase schema (optional legacy database)
  docs/test_evidence/         ← Real packet photos used in tests
  docs/legacy/                ← Early design blueprint and Flutter stack research
decks/seva-stage1/            ← SEVA FIRST 2026 Stage-1 submission deck (pptx + pdf)
decks/civictech-theme08/      ← Theme-08 CivicTech hackathon proposal deck (pdf + python builder)
diagrams/                     ← C4 conceptual architecture (png + html source)
evidence/                     ← SEVA optional supporting-evidence bundle (zip)
legacy/detector/              ← Old browser ONNX detector demo (offline copy)
tools/                        ← python-pptx deck generator used for the Stage-1 deck
.github/workflows/            ← GitHub Actions: build unsigned iOS IPA on a macOS runner
```

## 📱 Mobile app (Android + iOS)

- Flutter 3.47.2, Dart 3.13.2, package `gov.in.legalmetrology.auditor`.
- Android build: `cd mobile && flutter pub get && flutter build apk --release`.
- iOS project: `mobile/ios/` (bundle ID `gov.in.legalmetrology.auditor`, iOS 15.5+).
  `Info.plist` contains the camera, photo library and location permission texts.
- On-device AI: YOLOv8n TFLite (`mobile/assets/models/yolov8n.tflite`), ML Kit OCR, EAN-13 barcode.
- Sync target: the Cloudflare Worker `/api/audits` route (default in `lib/app/app_config.dart`).

### Get the unsigned iPhone app (IPA)

1. Push to `main` (changes under `mobile/**` trigger the build) or open
   **Actions → Build unsigned iOS IPA → Run workflow**.
2. Wait for the macOS runner to finish. Download artifact **`PakkaCheck-unsigned-ipa`**.
3. Unzip it. You get `PakkaCheck-unsigned.ipa`.
4. Sign the IPA with a free Apple ID using **Sideloadly** or **AltStore** on a PC/Mac.
5. Install on the iPhone. Turn on **Developer Mode** (iOS 16+ → Settings → Privacy & Security).
6. Free Apple ID limits: the app expires after 7 days, max 3 sideloaded apps, no push notifications.

No Apple certificate or secret is stored in this repository.

## 📊 Dashboards

- **Classic dashboard** (live): served by the Worker from `infra/worker/public/index.html`.
- **Dashboard v2** (redesign, single file): `website/public/dashboard-v2.html`.
  Midnight/Pearl themes, 5 accent colours, mobile layout.
  Screenshots: `website/screenshots/`. Theme and login notes: `website/THEME_LOGIN_REFERENCE.md`.
- Dashboard v2 is not deployed to the live Worker. To serve it, copy it to
  `infra/worker/public/` and deploy, or open it with a local static server.

## 🏗️ Architecture (three trust zones)

1. **FIELD — officer phone**: on-device YOLO/TFLite coin+label detection, ML Kit OCR, coin calibration,
   rule engine, offline queue. Works with **zero network**.
2. **TRUSTED GOV EDGE**: serverless Worker — auth (PBKDF2), signed uploads, idempotent sync,
   hash verification, task dispatch. KV namespace is the system of record.
3. **TRANSPARENCY LAYER**: sealed audit store, control-room dashboard, GPS compliance map,
   citizen verify portal, open statistics.

## 🚀 Deploy the Worker

```bash
cd infra/worker
npm i -g wrangler@3
wrangler kv namespace create DB        # replace id in wrangler.toml
wrangler deploy
```

No other infrastructure is required — the entire backend is one Worker + one KV namespace (zero procurement).

## ⚖️ The coin maths

```
D_ref  = 27.00 mm  (RBI ₹10 spec)
d_coin = detected coin diameter in px
scale  = 27.00 / d_coin            # mm per pixel
h_mm   = h_px × scale              # any measured letter-height
# ±0.30 mm guard band at legal limits → FAIL / OFFICER REVIEW / PASS
```

## 👥 Team Outliers
Rahul Kumar (Lead) · Aryan Singh · Himanshi Jakhar · Ajay Tewatia · Vishwanath Sharma

## 📜 Key legal & standards references
Legal Metrology Act 2009 · LM (Packaged Commodities) Rules 2011 (Rules 6, 7/Table-I, 9, 18(2)) ·
Bharatiya Sakshya Adhiniyam 2023 §61–63 · RBI coin specification · GS1 GTIN · NIST FIPS 180-4 (SHA-256)

> ⚠️ No credentials of any kind are stored in this repository. Deployment secrets live outside Git.
> Demo accounts in the dashboards are sample data only. Rotate all old keys before real use.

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
infra/worker/                 ← Cloudflare Worker source (dashboard + REST API + KV schema + cron)
decks/seva-stage1/            ← SEVA FIRST 2026 Stage-1 submission deck (pptx + pdf)
decks/civictech-theme08/      ← Theme-08 CivicTech hackathon proposal deck (pdf + python builder)
docs/                         ← 12-point ideation dossier, portal answers, references, test log
diagrams/                     ← C4 conceptual architecture (png + html source)
evidence/                     ← SEVA optional supporting-evidence bundle (zip)
tools/                        ← python-pptx deck generator used for the Stage-1 deck
```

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

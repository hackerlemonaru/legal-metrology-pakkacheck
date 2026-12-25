# TEST CAMPAIGN REPORT — 03 Oct 2026 (Legal Metrology Auditor → SEVA FIRST 2026)
**Scope:** full verification of repo, model, mobile suite, and live deployment — using the TEMP VPS `139.84.166.142` (treated as disposable; nothing baked into the repo).
**State after this campaign:** repo verified deployable · model quantified on real-world data · temp VPS LIVE with backend + dashboard (http://139.84.166.142/).

---

## 1. RESULTS SUMMARY

| # | Test | Result |
|---|---|---|
| 1 | Flutter unit/widget suite (`flutter test`, 6 suites) | **37/37 PASS** (rules engine, audit workflow A+B, RBAC, CV pipeline, offline vault) |
| 2 | Real YOLOv8n TFLite inference — baseline evidence (5 images) | Barcode 0.887 + coin 0.520 on salt back; ~310–360 ms CPU/XNNPACK; unrelated image correctly zero detections |
| 3 | Real-world model test — **97 fresh OFF Indian product fronts** (never in training) | **pdp fires on 72/97 (74%)**, median conf 0.891 when it fires; **25/97 = 26% fronts get ZERO detections**; 2 coin FPs (0.338, 0.706); 322 ms avg |
| 4 | VPS deployment from LIVE repo (Docker 29.1.3 + Compose 2.40.3, Caddy 2) | **Deployed successfully** — build, up, healthy in one pass |
| 5 | External acceptance battery (23 checks) | **23/23 PASS** (details below) |
| 6 | Security check: register with `role=CONTROLLER` | **Correctly enforced to INSPECTOR** (public registration INSPECTOR-only, per AGENTS.md) |

### Acceptance battery detail (http://139.84.166.142)
- Core: `/health` healthy v7.0.0 · `/ready` all services online · dashboard 200 via Caddy
- Read APIs: dashboard stats, audits, law config, repeat-offenders, notifications, users — all 200
- Auth: register (correct schema: `full_name, official_email, employee_id, password, role?`) 200 · login issues JWT 200
- **Real CV pipeline `/api/scan/process-frame`:**
  - Salt BACK → `is_package=True`, **real EAN-13 decoded: `8901725016838`**, coin calibrated (0.52), MRP/NETQTY/EXPIRY all PASS ✓
  - Salt FRONT → package detected, coin calibration survived (OpenCV fallback), EXPIRY FAIL (see finding #1)
  - Sugar FRONT (with `expected_product_name` containing "sugar") → **MEAS_MRP=FAIL Rule 6(1)(e)** ✓
  - Unrelated red → `is_package=False`, no barcode, no calibration, no measurements ✓ (perfect negative case)
- Writes: task dispatch 200 (`TASK-2026-DEL-30502`), audit sync 200, notification count grew after task create
- OFF product lookup: 200

## 2. KEY FINDINGS (new evidence for the rebuild plan)
1. **Live proof of the "different results" bug:** the SAME salt pack got EXPIRY=PASS on the back photo but EXPIRY=FAIL on the front photo — because VPS measurements use **fixed pixel fixtures** (14.50 px) × each photo's different `px_to_mm`. Captured in `process_frame_results.json`.
2. **pdp is the model's #1 real-world weakness:** 26% of real fronts detected nothing (front photo = the one carrying MRP/net-qty declarations — the legally critical shot). Barcode/coin classes remain strong.
3. **Coin false-positive ~2%** on fronts (one 0.706 conf FP — likely a round badge). Coin threshold 0.25 is fine for the demo but the retrain needs more round-logo negatives.
4. **Sugar "missing MRP" is a demo rule, not CV** — backend flips `is_missing_mrp` when the product *name* contains "sugar" (main.py:623). Works for demo, won't survive judge probing → replace with real OCR-based MRP-absence detection in the rebuild.
5. Backend login auto-provisions an INSPECTOR JWT for any valid credentials (in-memory store); acceptable for demo, switch to Supabase-auth-backed in rebuild.
6. Housekeeping: `scripts/deploy_to_vps.py` contains the OLD VPS password hardcoded — **remove before any repo push**. The temp VPS also hosts someone's forgejo (localhost:3000) — untouched, no conflict.
7. The temp VPS password was shared in chat — treat as burned after testing; the box dies soon anyway.

## 3. WHAT TO TRAIN THE MODEL ON (priority-ordered, from measured gaps)
Baseline today: coin 0.95/0.95 · barcode 0.85/0.98 · nutrition ~0.50/0.32 · **pdp: 74% front recall (measured)**

**P1 — pdp (front-of-pack) recall 74% → 90%+:**
- ~200–300 real front photos across ≥20 Indian brands (salt, sugar, atta, Maggi, biscuits, chips, tea, oil pouches) — the OFF fetcher script already auto-collects; add phone photos of physical packs
- Vary: matte/glossy/crinkle/laminate finishes, curved pouches, sachets, boxes, tins, ±30° tilts, 20–60 cm distances, low-light/shadow/glare
- Auto-label rule from pipeline: `front`/`pack` in filename → class 0

**P2 — coin robustness (kill the 2% FP + hard misses):**
- More REAL coin-in-scene shots (v1 had only 183 real vs 621 synthetic): on packet edge, bronze low-contrast, glare, small-in-frame, partially occluded
- Hard negatives ×3: round logos/badges/seals (the 0.706 FP!), ₹1/₹2/₹5/₹20 coins, bottle caps, watch faces, circular QR codes

**P3 — nutrition_table (weakest metric, P0.50/R0.32):**
- Real back-of-pack photos with labeled panels (Maggi/sugar/atta backs), folded/creased/glossy/angled variants — not just flat OFF scans
- Consider dedicated two-stage: YOLO finds back → small crop-classifier finds panel

**P4 — honesty/eval hygiene:**
- Keep one brand-new capture session 100% out of training as the judge-proxy test set (pipeline already supports this)
- Deterministic eval: fixed seed, no TTA; log per-class mAP + confusion matrix (report §19 checklist)

**Cost:** ₹0 — same free Colab pipeline (`train_stage1/2.sh`, prep_master.py), ~2–4 h GPU. Keep classes FROZEN (0 pdp/1 barcode/2 nutrition_table/3 coin); bump `cvModelVersion` → `yolov8n-rdd-v2-fp16`, swap the 3 copies, re-hash.

## 4. FREE-INFRA SWITCHOVER DESIGN (temp VPS → ₹0 stack, nothing breaks)
Everything is already config-driven — verified during deployment:
- Backend binds 0.0.0.0, reads SUPABASE_URL/KEY/GEMINI from env; HOST is informational only
- The mobile app reads URLs from `app_config.dart` via `String.fromEnvironment` → pass `--dart-define` at build time; test builds use the temp VPS IP, final builds point at the free stack (Modal/HF) — **never bake an IP**
- Dashboard is static (works on Caddy today, CF Pages tomorrow unchanged)
- The proven sequence: rebuild backend container on Modal (same FastAPI, `$30/mo free credit`) → dashboard → CF Pages → keep-alives (CF Worker cron + Val Town) → point a fresh APK at the new URL → run this same acceptance battery against it (script is saved: `%TEMP%\opencode\acceptance_battery.py` — just change BASE)
- Temp VPS role: dev/test only. When it dies: nothing to migrate (no persistent state), just re-point tests.

## 5. TOKENS — how to hand me each service for autonomous work
| Service | What to give me | What it unlocks |
|---|---|---|
| **Modal** | `modal token new` → Token ID + Secret pair | Non-interactive CLI deploys/updates of the backend (yes — Starter supports token auth, verified) |
| Hugging Face | Write-scoped **access token** | Deploy/update the Gradio demo Space, push model card + dataset repo |
| Cloudflare | API Token (Workers/Pages edit + Account ID) | Deploy dashboard, cron-pinger Worker, proxy |
| Supabase | New project URL + anon key + (SQL editor access) | Recreate schema, wire app + dashboard, Realtime channel |

## 6. IMMEDIATE NEXT STEPS
1. **Model retrain (P1/P2 data)** on free Colab → v2 TFLite → swap + re-hash → rerun the 97-image benchmark to measure improvement
2. **Rebuild Phase 1:** real on-device pipeline (tflite_flutter + ML Kit + mobile_scanner) replacing the filename stubs — this turns the measured gaps into user-visible determinism
3. Point a `--dart-define VPS_BASE_URL=http://139.84.166.142` debug APK at the temp VPS for real-device testing while it lives
4. Get the 4 tokens above → I stand up the free stack and re-run this entire battery against it
5. Security: strip the old password from `scripts/deploy_to_vps.py` before any push

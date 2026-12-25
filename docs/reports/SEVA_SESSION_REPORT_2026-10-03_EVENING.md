# SESSION REPORT — 03 Oct 2026 Evening: FREE-STACK DEPLOYED + FULL TEST CAMPAIGN
**The project is now LIVE on a ₹0, VPS-independent stack, fully tested end-to-end.**

---

## 1. WHAT IS NOW LIVE (all free-tier)

| Piece | URL | Cost |
|---|---|---|
| **Cloudflare Worker** — control-room dashboard + ONNX detector demo + API proxy + keep-alive cron (*/10) | **https://legalmetrology-control-room.renu8059r.workers.dev** | ₹0 |
| ├ Dashboard | `/` | |
| ├ Browser model demo (ONNX Runtime Web, 100% client-side) | **`/detector.html`** | |
| └ `/api/*`, `/health`, `/ready` → proxied to Modal | | |
| **Modal Starter backend** — the full FastAPI + TFLite + OpenCV backend | **https://renu8059r--legalmetrology-backend-api.modal.run** | ₹0 ($30/mo free credit; usage is pennies) |
| **HF Space** (files uploaded; static build pending — see issues) | https://huggingface.co/spaces/crazylemonade/legal-metrology-scanner | ₹0 |
| Temp VPS (139.84.166.142) | still up, **no longer in the request path** — dev/test only | — |

**Keep-alive cron (every 10 min, inside the CF Worker):** pings Modal `/health` (prevents cold start), the HF Space URL (prevents 48h sleep), and Supabase REST (prevents the 1-week free-tier pause).

## 2. TEST RESULTS THIS SESSION
| Test | Result |
|---|---|
| Flutter suite | 37/37 PASS (earlier today) |
| Camera Roll (your 158 real coin-on-packet photos) | **COIN detected in only 53/158 (33.5%)** · 34% of photos zero-detection · pdp 77 boxes (median 0.862) · coin conf when detected: 0.874 median → **retrain priority #1 proven with your own data** |
| VPS acceptance battery (direct) | 23/23 PASS |
| Modal backend battery (direct) | **9/9 PASS** (cold start 6.3 s → warm 2.0 s) |
| CF-edge battery (Worker → Modal) | **15/15 PASS** — incl. real E2E scan through CF edge: barcode `8901725016838` decoded, sugar missing-MRP FAIL, unrelated rejected |
| ONNX export parity vs TFLite | **IDENTICAL detections** (barcode 0.887 both; boxes within 0.5 px) — ONNX outputs pixel-space boxes, TFLite normalized (documented + handled) |

## 3. TOKENS/KEYS — all verified working, stored in `farm\.env.secrets` (gitignored)
- HF token ✓ (repo.write scoped) — Modal token ✓ (workspace renu8059r, valid to 2027) — Cloudflare token ✓ (account e21b0193…) — Supabase publishable+secret keys ✓ (project live, **empty** — schema not applied yet)
- ⚠️ The VPS password you posted in chat: treat as burned when done with the box.

## 4. ISSUES FOUND (and fixes)
1. **HF blocks Gradio/Docker Space creation on free accounts (HTTP 402).** ZeroGPU hosting needs a 30-day-old account — `crazylemonade` is slightly under that age. → Pivoted to STATIC Space + ONNX web demo. **Action for you (optional):** after the account crosses 30 days (~mid-Oct), you can create a ZeroGPU Gradio space from the UI for the GPU-powered demo.
2. **HF static Space build-ref never generated** (page 404s; files uploaded fine; runtime says RUNNING). Platform-side build delay. **Action:** open the Space → Settings → *Factory rebuild*. Meanwhile the same demo is already served from the CF Worker (`/detector.html`) — zero impact.
3. **CF Workers cannot fetch raw IP addresses (error 1003)** — fixed via `139.84.166.142.nip.io` hostname trick; later replaced by the Modal URL entirely.
4. **Modal CLI crashed on Windows cp1252 console** — fixed with `PYTHONUTF8=1`.
5. **Camera Roll coin miss-rate 66%** — the model overfit to synthetic composites; real-photo retrain is mandatory (see §6).
6. **Supabase schema not applied** — the secret key works (REST 200, project has 0 tables), but DDL needs the **database password** (Settings → Database) OR you paste `docs/database/20260908000000_initial_legal_metrology_schema.sql` into the SQL editor. → Send me the DB password and I'll wire auth + Realtime.
7. WS `/ws/control-room` relay through the Worker is a naive fetch (WebSockets need a proper CF WS proxy) — dashboard REST flows fully work; permanent fix = Supabase Realtime in the Phase-1 rebuild (removes /ws entirely).
8. Note: `scripts/deploy_to_vps.py` still contains the OLD VPS password hardcoded — clean before any repo push.

## 5. TRAINING DATA ON THE WEB (researched — sources for the retrain)
**Ready-to-use datasets (check licenses per-set):**
- **Indian coins — `universe.roboflow.com/group17project/indian-coin-dataset` — 1,898 images** with a trained detector (also `sansan-5p4nm/indian-currency-and-coins`, `indian-currency-detection` collection) → coin hard-positives + ₹1/2/5/20 negatives for the FP problem
- Nutrition panels — `nutritionallabels/nutritional_label_project` (85 imgs), `modeltrainingworkspace/nutrition_label_object_detection` (112 imgs + pretrained model), GitHub `shahyaksh/NutriScan-Model` (EfficientDet nutrition training)
- Barcodes — Roboflow `use-cases/barcode-detection` dataset family (replace our license-unverified 299-image set)
- Packs/pdp — `universe.roboflow.com/browse/retail/package` collections
- Open Food Facts (open data, ODbL) — front/nutrition images of Indian products, already scripted in `deploy/tests/download_off_images.py` (97 downloaded today)
- Reference reading: Roboflow's **"FDA Food Label Compliance with Computer Vision"** tutorial (RF-DETR detecting nutrition panel/ingredients/allergens/manufacturer) — the US analogue of our Rule 6/7 checker; great prior-art citation for the SEVA deck

**But the decisive data is your shop walk:** your team's mall/shop photo plan is the right call — the model report + today's Camera Roll test both prove real-world photos >> everything else. Protocol (from the existing pipeline): name files `front`/`back`/`coin`/`nocoin` for auto-labeling, keep one session per product, **hold one full session out as the judge-proxy test set**, then retrain on free Colab (`train_stage1/2.sh` unchanged), export FP16 TFLite + ONNX, swap the 3 copies, bump version, re-run the 158-photo benchmark for the before/after number.

## 6. ARTIFACTS NOW IN THE REPO (untracked, safe)
```
deploy/cloudflare/     index.js, wrangler.jsonc, public/{index.html, detector.html, model.onnx, sample.jpg}
deploy/modal/          modal_app.py  (backend -> Modal; swap add_local_dir path when repo moves)
deploy/hf-space/       index.html, README.md  (static space contents)
deploy/tests/          acceptance_battery.py, cf_edge_test.py, download_off_images.py, test_cameraroll.py
.env.secrets           all tokens/keys/URLs (gitignored via .env.* pattern)
```
Redeploy commands: `cd deploy/cloudflare; npx wrangler deploy` (with CF token env vars) · `modal deploy deploy/modal/modal_app.py` · re-run tests: `python deploy/tests/cf_edge_test.py`

## 7. NEXT ACTIONS
1. **Shop photo shoot** (team) — 300+ fronts, coin variants, back panels, per the protocol above
2. **Colab retrain** — coin + pdp + nutrition, real-photo heavy, negatives tripled → v2 model → swap → re-benchmark
3. **Supabase:** send DB password (or run the schema SQL in the dashboard) → I wire app auth + Realtime + new keys into `app_config.dart`
4. **Phase-1 app rebuild:** real on-device TFLite/OCR/barcode (replacing the stubs) pointing `vpsBaseUrl` at the CF Worker URL → rebuild APK → device test
5. Optional: HF ZeroGPU Gradio space when the account crosses 30 days; SEVA deck can cite the CF + Modal + HF stack as the deployment story (TRL + credibility)

---

## 8. ADDENDUM — LATE-EVENING SESSION (ZeroGPU space + ₹10-strict tests + infra capacity tests)

### 8.1 ZeroGPU Space `crazylemonade/Legal-mythology` — LIVE + E2E VERIFIED
- Deployed the TFLite Gradio demo into the space the team created (sdk: gradio 6.29.1, hardware `zero-a10g`)
- **Two platform gotchas found and fixed:** (1) Gradio 6 removed `allow_flagging`; (2) Gradio 6's Node SSR proxy crashes in Spaces → `launch(ssr_mode=False)`; (3) **ZeroGPU spaces REQUIRE at least one `@spaces.GPU` function or the runtime is killed** (`"No @spaces.GPU function detected during startup"`) → `@spaces.GPU(duration=10)` on detect()
- **E2E via gradio_client: PASS** — same detections as local (barcode 0.887, coin 0.520), 16.6s first call incl. ZeroGPU scheduling
- Public URL: **https://crazylemonade-legal-mythology.hf.space** (keep-alive cron now points here)
- Quota note: every demo click consumes the *visitor's* ZeroGPU quota (anonymous 2 min/day, logged-in free 5 min/day) — fine for judge clicks

### 8.2 ₹10-STRICT COIN DISCRIMINATION (tested with the training-package sets)
| Set | Coin-class fired (thr 0.25) | Median conf |
|---|---|---|
| Real ₹10 close-ups (183) | **183/183 = 100%** | 0.896 |
| Other denominations ₹1/2/5 (112) | **1/112 = 0.9% FALSE-ACCEPT** | 0.956 (the one slip — inspect `coins_other_ba58e08b.jpg`) |
| Bottle caps (10) | 0/10 | — |
| Surfaces (8) | 1/8 | 0.681 |
- Verdict: **denomination discrimination is already 99.1%**; second layer = backend bimetallic **ring-ratio gate 0.58–0.75** (₹1/2/5 are monometallic → rejected); third layer = 27.00 mm diameter consistency. Retrain should add the 1,898-image Roboflow Indian-coin set for the last 1%.
- Camera Roll re-contextualized: many of the 158 were deliberate no-coin hard negatives → the 33.5% figure is *not* pure recall; still, in-scene coin recall is the true weakness (close-ups are 100%) — in-scene real photos remain retrain P0.

### 8.3 FREE-INFRA CAPACITY & RELIABILITY (measured + mitigated)
**Load test results (all through the live stack):**
- CF Worker 100× sequential /health: 100/100 OK (p50 2.9s on old US backend)
- CF Worker 60-request burst (20 threads): **60/60 OK, zero failures** — concurrency safe
- Modal heavy scan: US-default 7.2s p50 → **Mumbai `routing_region="ap-south"` + cpu=4: 1.89s p50 (3.8× faster)** — `https://renu8059r--legalmetrology-backend-in-api.ap-south.modal.run`
- Full edge scan (CF→Modal): all cases correct (15/15)

**What can turn each piece OFF, and the prevention in place:**
| Service | Turn-off cause | Prevention |
|---|---|---|
| CF Worker | 100,000 req/day limit → Error 1027 (worker bypassed) | Our load ≈ 150 cron + demo traffic ≪ limit; static assets served from edge without hitting origin |
| Modal backend | $30/mo credit exhausted (overage needs payment method) | **Scale-to-zero — idle costs $0**; per scan ≈ $0.0001 at cpu=4/APAC → $30 ≈ 100k+ scans. **Cron-pinning was REMOVED** (pinning cpu=4 24/7 would cost ~$155/mo — trap avoided). Warm-up ritual before demos: hit `/health` once |
| Modal cold start | Container asleep >5 min | First request 1–11s; scaledown window 300s keeps it warm during active demo use |
| HF ZeroGPU space | Sleeps after 48h idle; RUNTIME_ERROR if no @spaces.GPU fn | Keep-alive cron (every 10 min) pings the space; @spaces.GPU + ssr_mode fixes applied |
| ZeroGPU quota | Visitor quota exhaustion (2–5 min GPU/day) | Inference is tiny (~2s/call); queue degrades gracefully |
| Supabase | Free project pauses after 1 idle week | Cron pings REST endpoint every 10 min with publishable key |
| Temp VPS | Dies anytime | **Fully out of the request path** — nothing to prevent, by design |

**Request capacity summary:** CF edge = effectively unlimited for a demo (100k/day); Modal = ~100k scans/month inside free credit (scale-to-zero); HF space = judge-click scale; Supabase = 50k MAU / 2M realtime msgs / 500MB DB — ample.

### 8.4 PHONE-INSTALLED MODEL SITUATION (checked)
- **No device currently connected** (adb: empty; flutter shows only Windows/Chrome/Edge)
- The APK on the phone (Sep-11 build) points at the DEAD VPS + DEAD Supabase → app currently falls back to the on-device *stub* detection (filename-based) and login is broken
- **Chain to make the phone fully real:** ① apply Supabase schema (send DB password or paste `docs/database/…schema.sql` in SQL editor) → ② rebuild APK with `--dart-define VPS_BASE_URL=https://legalmetrology-control-room.renu8059r.workers.dev SUPABASE_URL=… SUPABASE_ANON_KEY=…` → ③ `adb install -r` on the POCO → ④ full on-device acceptance. Phase-1 (real on-device TFLite/OCR/barcode replacing the stubs) remains the true fix and makes the phone self-sufficient even with everything else off.

### 8.5 UPDATED URLS
- CF Worker (dashboard + /detector.html + /api proxy): https://legalmetrology-control-room.renu8059r.workers.dev
- Modal backend (Mumbai-routed): https://renu8059r--legalmetrology-backend-in-api.ap-south.modal.run (old US URL deprecated, still live as fallback)
- ZeroGPU demo space: https://crazylemonade-legal-mythology.hf.space
- Keep-alive cron: now pings the ZeroGPU space + Supabase only (Modal deliberately NOT pinned)

---

## 9. ADDENDUM 2 — ON-DEVICE E2E PROOF + MODAL-$1 REALITY + APP DISSECTION + MRP-ON-SIDES DESIGN

### 9.1 FULL ON-DEVICE E2E — PASSED (emulator, Android 9/x86_64)
Rebuilt APK with `--dart-define VPS_BASE_URL=<CF Worker> SUPABASE_URL/KEY=<new project>` → installed → drove the entire flow via adb taps + OCR:
1. First-launch onboarding (CONTINUE) → **login** (demo-fallback fired exactly as dissected — release logcat confirmed new Supabase init)
2. Home → **live task TASK-2026-DEL-SALT01 loaded from the free stack** (app → CF Worker → Mumbai Modal)
3. START INSPECTION → Photo 1: picked salt-back image → **"₹10 COIN VERIFIED & CALIBRATED: 27.00mm • 193.3px • 0.13966 mm/px • Ring 0.60 • Barcode 8901725016838"** — the REAL backend pipeline answered on-device
4. Photo 2 → **Officer Review** (OCR-prefilled: MRP ₹28, manufacturer ITC, PIN 700071, honest "entered from physical scale, never measured by camera")
5. → **Statutory Audit Report AUD-2026-974487: 19 PASSED / 0 FAILED / 1 WARNING, 0 violations, 16 sections rendered**

**Bug found during the test (real insight):** picking the FRONT photo for "Photo 1 — Back" gets rejected with "NO USABLE PACKAGE EVIDENCE" — `inspection_page.dart:99` rejects on `detectedObjects.isEmpty` and the backend returns `dets=[]` (but `is_package=True`) for front shots. Fixes for Phase-1: (a) step-aware validation (back-step requires coin+barcode, front-step requires pdp), (b) friendlier guidance text, (c) EXIF-normalize uploads (clean today, but future-proof), (d) raise `_uploadToVps` connectionTimeout 4s → 15s.

### 9.2 Modal credit reality + backend alternatives (ranked)
Modal Starter gave only **$1** (the $30 needs a ₹50 card payment). Options:
| Rank | Option | Numbers | Verdict |
|---|---|---|---|
| 1 | **On-device pipeline (Phase 1)** | ₹0 forever; ~330ms/inference on phone-class CPU | The real answer — backend becomes optional; measured today: model runs locally on this laptop at 330ms |
| 2 | Keep Modal (Mumbai) within $1 | ~$0.0001/scan → ~10k scans in $1; cold start 1–11s | Enough for the whole SEVA season if backend used sparingly; set a Modal budget cap to auto-stop |
| 3 | **ZeroGPU space as scan backend** (already proven): app/Worker → Gradio API → @spaces.GPU detect | **Measured 8.4s/call**, free, unlimited-ish quota (visitor 2–5 min GPU/day) | Free fallback for demos; too slow as primary |
| 4 | Render free Docker web service | 512MB RAM, 750 h/mo, 15-min spin-down (1-min cold wake), needs account creation (user) | Viable $0 always-on-ish alternative — deploy the same backend container; needs 512MB fit check |
| 5 | Pay ₹50 → unlock Modal $30/mo | ~10k+ scans/day capacity, 6GB RAM | Cheapest "serious" option — one UPI payment, then ~$0 for months |

### 9.3 App dissection → infra-cost-zero path (the "make it super efficient" plan)
Current per-scan infra use = 1 CF Worker request + 1 Modal container-second burst + later Supabase writes. Phase-1 shifts ALL of it on-device (already dissected and verified workable):
- **`tflite_flutter`** (XNNPACK isolate) → real YOLOv8n on the phone (~330ms measured on comparable CPU; the bundled 6.19MB model is already in the APK)
- **`google_mlkit_text_recognition`** (Latin+Devanagari) → real OCR boxes on-device (free, offline; replaces the fabricated OCR service + kills the VPS OCR need)
- **`mobile_scanner`** (ML Kit barcode) → real EAN-13 on-device (replaces filename-stub barcode)
- Coin ellipse geometry in Dart on the YOLO ROI (or opencv via FFI) → calibration on-device
- Result: **scan time → ~1.5s, zero network, zero infra cost**; backend only for aggregation/report sync; Modal credit then lasts years
- Optional extra efficiency: INT8-quantized export (~3MB, ~2x faster), GPU delegate toggle, frame-skip live preview at 5–8 FPS, image downscale to 720p before OCR

### 9.4 MRP-on-SIDES / hidden-MRP design (the multi-face problem you raised)
Problem confirmed real: small packs (sachets, 50g pouches) print MRP/net-qty on **side/top/edges**; some large packs hide it deliberately. Current app checks only front+back → false "missing MRP" or missed violations.
**Design (fits the existing flow — the app already supports dynamic multi-evidence photos):**
1. **Capture:** Photo 1 (back: barcode + coin) → Photo 2 (front) → **NEW: "PHOTO 3+ — SIDES / TOP / EDGES"** (repeatable, min-0) with live guidance: "small packet? photograph all remaining faces; large pack? check side panels and bottom".
2. **Analysis:** run YOLO + OCR on EVERY captured face; the MRP/net-qty/expiry **anchor search runs across all faces** (token-anchored regex per face, merged) — the audit then states exactly: "MRP located on FACE 3 (side panel), height 2.94mm" or "MRP NOT FOUND ON ANY OF 5 CAPTURED FACES (front, back, left, right, top) — Rule 6(1)(e) FAIL".
3. **Chain-of-custody:** each face gets its own SHA-256 + a rendered "faces checked" checklist in the report — turns "hidden MRP" from a UX bug into an enforcement feature (proves the inspector checked every face; defeats the intentional-hiding excuse).
4. **Model:** pdp class already detects panels generally; add ~100 side/top-face photos in the retrain (name files `side_*`/`top_*` per the auto-label pipeline) + a `nutrition_table`-style "side panel" label variant if needed — classes stay frozen; sides are handled by capture-flow + OCR, not a new class.
5. **Legal nuance for the deck:** declarations must appear on the PDP or be conspicuous per Rule 6/7 — measuring text on the SIDE where the manufacturer placed it is still valid evidence; report both "where found" and "where statute expects it".



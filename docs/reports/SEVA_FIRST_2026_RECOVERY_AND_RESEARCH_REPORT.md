# FULL RECOVERY & RESEARCH REPORT — Legal Metrology Packaging Auditor → SEVA FIRST 2026
**Report date:** 03 Oct 2026 | **Prepared by:** OpenCode (research-only, nothing built/modified)
**Sources:** Local repo `C:\Users\aryan\Documents\farm`, backup `C:\Users\aryan\Documents\Legal-mythology`, OCR of `team-outliers.pdf` + `application.pdf` (vector PDFs, extracted via PyMuPDF render + Tesseract 5.4), PPTX parse via python-pptx, live web research (DTU SEVA portal, MoE SEVA site, Hugging Face docs, Cloudflare docs), live pings of old VPS + Supabase.

---

## 1. EXECUTIVE SUMMARY

| Question | Answer |
|---|---|
| **Is the project recoverable?** | YES — 100%. Full working code, APK (61.8 MB), model (6.19 MB TFLite), VPS mirror, DB schema, test evidence, docs — all intact locally. |
| **Is the old infrastructure alive?** | **NO.** Vultr VPS (139.84.147.19) is DOWN and Supabase project (`mkqzkschlajjfhyivrkd`) is DEAD (DNS no longer resolves). Redeploy requires a new backend host + a NEW Supabase project + APK rebuild with new URLs. |
| **Can it deploy on HF + Cloudflare Workers + Cloudflare Pages?** | **YES** (hybrid). Recommended: HF Docker Space = FastAPI backend; Cloudflare Pages/Workers-static-assets = dashboard + Flutter-web; Cloudflare Worker = API proxy (hides keys, headers, keep-alive). Caveat: **HF Docker Spaces now require a PRO plan ($9/mo)** to create. Details in §6. |
| **Where are we in SEVA FIRST 2026?** | Team registered + SUBMITTED (Oct 1) under **Category II — Diploma & Higher Education, National Level** (Team Outliers, JC Bose University). We are in **Stage-II Screen (2–11 Oct)** — the 22-slide submission deck is the urgent deliverable. |
| **PPT template** | 22 slides, 16:9, Office default theme (Calibri, accent #4472C4), 3 logos per slide. Both local copies identical (SHA-256 `591B5C8B…BA70`, 493,397 bytes). Structure must be preserved exactly. |

---

## 2. WHAT THE PROJECT IS

- **Problem:** SIH26034 — *"Software System to check compliance of Packaged Commodities under Legal Metrology (Packaged Commodities) Rules, 2011 by scanning products, images and labels."*
- **Sponsoring Ministry:** Ministry of Consumer Affairs, Food & Public Distribution (DoCA).
- **Version:** App 7.0.0 "2026 Edition", law config `2026-09-07-v7` (Jan Vishwas 2026 indexed).
- **System:** Flutter Android app (inspector scans back+front of package + ₹10 coin for physical mm calibration) → YOLOv8n TFLite detects `pdp / barcode / nutrition_table / coin` → ML Kit OCR (Latin+Devanagari) → EAN-13 barcode decode → 16-section legal audit (Rule 7 height checks, First Schedule MPE, Rule 9(4)/9(6), Rule 18(2), Section 36 compounding ₹ bands) → Supabase + FastAPI VPS → web control-room dashboard.
- **Honesty rules locked (AGENTS.md):** no fake CV-mass claims, ₹10-coin-only calibration (27.0 mm), ±0.30 mm uncertainty reported, `UNSCHEDULED CHECK` wording, inspector-only public registration, mock-first ScanEngine.

---

## 3. FULL ASSET INVENTORY — WHAT WE HAVE WITH US

### 3.1 Live git repo — `C:\Users\aryan\Documents\farm` (branch `master` @ `06d52bc`)
Everything below exists and is tracked/committed except research MDs (untracked but present):

| Component | Path | State |
|---|---|---|
| Flutter app (48+ Dart files) | `mobile/` | Intact — 16 features (onboarding, auth, home, tasks, unscheduled check, inspection, officer review, audit report, history, drafts, image/label modes, admin dashboard) |
| CV services | `mobile/lib/services/cv/` | object_detection (TFLite), coin_calibration (OpenCV ellipse+ring-ratio), ocr (ML Kit v2), barcode (EAN-13), measurement (zero-fixture mm), target_element_selector, image_quality |
| Rules engine | `mobile/lib/core/law/rules_engine.dart` + `legal_constants.dart` | Locked legal tables (Rule 7 5-row, First Schedule 9-row MPE, Rule 9, Rule 18(2), Sec 36/Jan Vishwas) |
| Release APK | `mobile/build/app/outputs/flutter-apk/app-release.apk` | **61,845,678 bytes**, SHA-256 `a2d886bb…af3e2`, built 11 Sep 2026 13:04 IST, Flutter 3.47.2 / Dart 3.13.2, package `gov.in.legalmetrology.auditor` |
| TFLite model | `mobile/assets/models/yolov8n.tflite` | 6,188,144 bytes, SHA-256 `fed290ec…cb84e`, YOLOv8n FP16/FLOAT32 IO, 640×640, ~260–340 ms CPU/XNNPACK |
| Backend | `backend/app/main.py` (52,917 B), `Dockerfile`, `requirements.txt` | FastAPI single-file: `/api/scan/process-frame` (YOLO+OpenCV coin+barcode), `/api/ai/vertex-test`, `/api/ai/extract`, `/ws/control-room`, auth RBAC, dashboard stats, audits, tasks, notifications, repeat-offenders, law config, OFF lookup, image-audit (Rule 18(2)) |
| Web dashboard | `web/index.html` (83,702 B) | Static Tailwind + Leaflet control room (gov theme `#0F2B5B`/`#B45309`), KPIs, triage, heatmap, repeat offenders |
| Infra files | `docker-compose.yml`, `Caddyfile` | Compose: backend (8 CPU/16 GB) + Caddy; Caddy: `:80` file-server `/srv/web` + proxy `/api/* /ws/* /health /ready /docs` |
| Deploy/backup scripts | `scripts/` (20) | `deploy_to_vps.py` (paramiko SFTP + compose), `vps_full_backup.py`, acceptance/E2E tests, 3 demo runners (salt-clean, sugar-MRP-fail, unknown-product) |
| CV test rig | `cv/` | 5 inference/verification scripts, docs, test images/results |
| Tests | `mobile/test/` (6 Dart suites) | audit_workflow, cv_pipeline, pure_dart_rules, rbac_and_models, rules_engine, widget |
| DB schema | `docs/database/20260908000000_initial_legal_metrology_schema.sql` (16,529 B) | Tables: profiles, products, inspection_tasks, audits, audit_evidence_photos, audit_check_results, notifications + RLS + immutability trigger |
| Law blueprint | `SIH2026_MASTER_LEGAL_METROLOGY_COMPLIANCE_BLUEPRINT.md` (38,438 B, 701 lines) | Master v7 legal/math blueprint — **this is the "v7" source of truth** (the literal filename `LEGAL_METROLOGY_..._v7.md` from AGENTS.md does not exist on disk — doc-name mismatch, content exists here) |
| Training doc | `SIH26034_YOLO11_BARCODE_TRAINING_AND_WASM_COMPLIANCE.md` | YOLO11n fine-tune plan for MSI AMD laptop (DirectML or CPU 30–50 ep, ~1.5–2 h), Roboflow barcode dataset (~1,200 imgs), export INT8 TFLite (~3.1 MB)/ONNX opset-12, zxing-wasm on-device decode |
| Handover | `HANDOVER_SIH26034.md` | Complete runbook (build, deploy, demo, security) |
| Extra research | 10+ SIH MDs | Elite role-based scanner plan, system integration, blunt reality check, deep research, due diligence |

### 3.2 Backup snapshot — `C:\Users\aryan\Documents\Legal-mythology\project-context\`
A copy of `VPS_BACKUP_2026-09-11` (also exists at `farm\VPS_BACKUP_2026-09-11\` + zip). **60 files / 87.4 MB**, manifest-verified (SHA-256 each):

- `apk/app-release.apk` — the release APK + `APK_INFO.txt` (install commands, HyperOS install caveats)
- `models-all/` — 3 identical TFLite copies (backend/mobile/cv) + `MODEL_CARD.md` (locked classes + thresholds: backend `{0:.25, 1:.35, 2:.35, 3:.25}` NMS IoU .50; mobile `{0:.30, 1:.40, 2:.40, 3:.25}`)
- `vps-files/` — EXACT mirror of live `/opt/legalmetrology` (compose, Caddyfile, `.env`, backend main.py, model, web/index.html) — **fully re-deployable standalone**
- `api-snapshots/` — live API responses at backup (health, dashboard stats, law config, audits, tasks, notifications, repeat offenders, `vertex_test` = VERTEX_OK)
- `meta/` — VPS system info, docker ps/images, compose inspect, remote hashes, backend health, UFW/ports (22/80/443/8000)
- `test-evidence/` — 4 hash-verified photos (Aashirvaad salt back/front, Uttam sugar no-MRP, unrelated red)
- `project-refs/` — env template, Caddyfile, Dockerfile, requirements, supabase schema, deploy script, acceptance test

### 3.3 Physical device & demo assets (at hackathon end)
- Xiaomi/POCO `24066PC95I` (Android 15) had APK + evidence staged at `/sdcard/Download/`
- Demo products: Aashirvaad Salt 1kg GTIN `8901725016838` (compliant), Uttam Sugar GTIN `8906008812190` (missing-MRP → Rule 6(1)(e) FAIL, Sec 36(1) band ₹15k–₹25k), unknown GTIN path (Open Food Facts v3)

### 3.4 LIVE INFRASTRUCTURE STATUS (checked today — CRITICAL)
| Service | Endpoint | Status today |
|---|---|---|
| Vultr VPS | `http://139.84.147.19/health` | **DEAD — timeout** (instance destroyed/expired) |
| Supabase | `https://mkqzkschlajjfhyivrkd.supabase.co` | **DEAD — DNS does not resolve** (project deleted) |
| Gemini/Vertex key | VPS `.env` | Was EMPTY at backup (compose default used) |

**Implication:** "re-deploy" = provision new backend host, create a NEW Supabase project + run the schema SQL, update `mobile/lib/app/app_config.dart` (supabaseUrl/anonKey/vpsBaseUrl) + backend `.env`, rebuild APK. Everything needed for this exists in the backup. The old `.env` anon key (`sb_publishable_el6SDZ…e9Y`) and hardcoded URLs must be treated as dead.

### 3.5 Not ours / ignore
- `winr1.apk` (Downloads, 22 MB) — a React Native app, unrelated.
- `farm` folder also contains unrelated side projects (FarmSetu deck, SIH26124 bus context, Perplexica, study guides, wukong scripts) — do not confuse with the Legal Metrology project.
- Second SEVA project Pashu360 (Kurien Vision/Innovation, SIH26128): repo zip `pashu360-main.zip`, deck `pptr.pdf`, live at `pashu360.vercel.app`, github `rahul-dev03/pashu360` — separate submission by same 5 members (Local Community Level).

---

## 4. SEVA FIRST 2026 — COMPETITION RESEARCH (verified from official sources)

### 4.1 What it is
- **SEVA FIRST Innovation Challenge (SFIC) / Rashtriya Youth Innovation Challenge (RYIC) 2026** — national platform under **Seva Sankalp Abhiyan, Ministry of Education** (Viksit Bharat @2047). Launched at **Delhi Technological University, 19 Sep 2026**; portal live 25 Sep 2026.
- Official sites: **`https://sewafirstryic.dtu.ac.in`** (DTU portal — our zone) and `https://sevafirst.mic.gov.in` (MoE site). DTU portal is itself served through **Cloudflare** (104.21.x/172.67.x). Daily live orientation sessions 12–1 PM & 3–4 PM (AICTE Webex).
- **Prize pool:** ₹2 Cr (DTU portal). MoE site: per theme ₹10L / ₹5L / ₹3L across School, ITI/Polytechnic, University categories.
- **3 Categories:** I School & Vocational (Class V–ITI) · **II Diploma & Higher Education (Diploma/UG/PG/PhD — OURS)** · III Industry & Government.
- **2 Tracks:** A Product/Technology (ours — software system) · B Business Model/Governance.
- **Northern Region coordinated by DTU** covers Delhi NCR, **Haryana (without Chandigarh)**, Punjab, Chandigarh, HP, Uttarakhand, Ladakh, J&K → JC Bose University Faridabad = Northern Region.
- MoE site lists 5 national themes: Swachh & Sustainable Bharat; Samriddh Annadata; Swasth & Samavesh; Shikshit & Kaushal; **Surakshit Bharat** (Manufacturing · Mobility & Infrastructure · Safety · **Digital Public Infrastructure** — natural fit for consumer-protection/DPI metrology compliance).
- **Evaluation criteria:** problem clarity, originality, feasibility, cost, impact, scalability.

### 4.2 Official stages & dates (DTU portal `/events`)
| Stage | Dates | Activities |
|---|---|---|
| I — Ideate | 19 Sep – 1 Oct 2026 | PS launch, registration, idea submission ← **we registered 1 Oct (Status: SUBMITTED)** |
| **II — Screen** | **2 – 11 Oct 2026** | Scrutiny, eligibility, shortlisting ← **WE ARE HERE (3 Oct) — deck due** |
| III — Build & Evaluate | 12 Oct – 10 Nov 2026 | Mentoring, lab/fabrication access, prototype dev, interim review |
| IV — Validate & Test | 11 – 19 Nov 2026 | Field trials, demos, user feedback, refinement |
| V — Final Select | 20 – 26 Nov 2026 | Final reports, jury, finalist selection |
| VI — Results | TBD | National Innovation Exhibition, Grand Finale |

> The "75-day work plan" slide in the template maps to Stage-III + IV (Oct 12 – Nov 19 ≈ 39 days + post-selection runway; present it as a 75-day program including post-selection hardening).
> MoE south-zone site separately mentions national finale at IISc Bengaluru around 10–17 Dec 2026 (indicative).
> Portal banner: "Sign In and Sign Up will open once the official problem statements are released" — our registration went through Oct 1 regardless; verify submission completeness inside the portal account.

### 4.3 Our team registrations (extracted via OCR from the two uploaded PDFs — both are vector PDFs with no text layer)
**Team 1 — "Team Outliers" (THE FARM / LEGAL METROLOGY PROJECT)** — SEVA 2026 Registration Confirmation
- Team ID `4248c55e-3e40-406d-b721-cfbd0b1f6e319` (OCR of 4248c55e-3e4?-406d-b721-cfbd?b1?fe319 — verify in portal), **Status: SUBMITTED** (1 Oct 2026, 10:21 PM)
- Institution: **JC BOSE UNIVERSITY** (NH-2, Sector 6, Mathura Road, Faridabad, Haryana 121006)
- Applicant/Leader: **rahul kumar** (Team Lead; contact details removed from the public copy)
- Level: **National Level Innovation**; Category: Diploma & Higher Education; Participation: Team/Group (5)
- Members: 1) rahul kumar (Leader) 2) Aryan Singh 3) Himanshi Jakhar 4) Ajay Tewatia 5) Vishwanath Sharma
- Problem statement submitted: the SIH26034 Legal Metrology packaging-compliance text (smartphone-based system, known physical reference, measurable dimensions…)

**Team 2 — "Kurien Innovation" (PASHU360 livestock, SEPARATE submission)** — Team ID `a9ac3951-81b0-4abd-8d07-9b9889c1d4a8`, Status SUBMITTED (1 Oct, 8:18 PM), **Local Community Level**, applicant Aryan Singh (Civil Engg, 1st yr), same 5 members. Its own full context doc exists: `PASHU360_SEVA_PROJECT_CONTEXT.md` (inside the uploaded zip).

### 4.4 PPT template — `Open Submission-DIPLOMA & HIGHER EDUCATION.pptx` (from HF bucket `crazylemonade`)
- **22 slides, 13.33 × 7.50 in (16:9)**. Theme: **Office default** — fonts Calibri Light (headings) / Calibri (body); colors dk1 #000000, lt1 #FFFFFF, dk2 #44546A, lt2 #E7E6E6, accent1 **#4472C4**, accent2 #ED7D31, accent3 #A5A5A5, accent4 #FFC000, accent5 #5B9BD5, accent6 #70AD47.
- 3 logo images on every slide (keep untouched). Content placeholder per slide: L=0.92" T=2.00" W=11.50" H=4.76". Title placeholder T=0.40" H=1.45".
- **Mandatory slide order (locked):** 1 Title · 2 TEAM DETAILS · 3 Detailed problem statement · 4 Evidence/data/survey/interviews · 5 Existing solutions and limitations · 6 Proposed technical solution · 7 Conceptual architecture · 8 Working principle · 9 Preliminary calculations/simulation · 10 Estimated cost · 11 Expected beneficiaries · 12 Initial development plan · 13 Evidence of user/problem interaction · 14 75-day work plan · 15 Team composition and roles · 16 Resource/facility requirements · 17 Entry and Target TRL · 18 Technical drawings/calculations/simulation · 19 Literature/patent survey · 20 Laboratory/fabrication access · 21 Novelty and IPR potential · 22 REFERENCES
- Both local copies are byte-identical (SHA-256 `591B5C8B5EF6EC058CE3B1CD1F01D1F408EA834E0DE1098EC1D23CE67EFEBA70`, 493,397 B) and match the HF link.
- **Content we already hold for it (legal metrology):** real demo products + GTINs, 16-section audit structure, coin-calibration math (27.0 mm, ±0.30 mm), model card + hashes, live API snapshots (dashboard stats, audits, repeat offenders, VERTEX_OK), 4 hash-verified evidence photos, APK + physical-device audit, full blueprint for problem/limitation/architecture/cost slides, rules-engine legal tables for novelty/IPR (First Schedule MPE automation, Jan Vishwas 2026 indexed compounding), TRL: entry ≈ 4 (lab-validated prototype; POCO device demos) → target 6 (relevant-environment field validation in Stage-III/IV).
- Honesty guardrails for the deck (mirrors AGENTS.md + Pashu360 context rules): no fake claims, no invented surveys, no unmeasured accuracy claims, ±0.30 mm uncertainty stated, weights entered by officer, ₹10-only calibration, "UNSCHEDULED CHECK" naming.

---

## 5. DEPLOYMENT RESEARCH — "Hugging Face + Cloudflare Workers + Cloudflare Pages?"

### 5.1 Direct answer
**YES — the three services compose into a working (and demo-credible) architecture**, with 2026 caveats around Hugging Face pricing:

```
[Android APK]  ──HTTPS──▶  [Cloudflare Worker  api.<domain>]   (free, 100k req/day)
                                │  reverse proxy + CORS + hides GEMINI/SUPABASE keys
                                │  injects COOP/COEP if web-app needs SharedArrayBuffer
                                │  cron trigger pings Space to reduce cold-starts
                                ▼
                       [HF Docker Space: FastAPI backend]      (needs HF PRO $9/mo to create)
                                │  ai-edge-litert YOLOv8n TFLite + OpenCV coin + barcode
                                │  free CPU Basic: 2 vCPU / 16 GB RAM / 50 GB ephemeral disk
                                ▼
                       [NEW Supabase project]                  (schema SQL ready; old project dead)

[Judges' browser] ──▶ [Cloudflare Pages (or Worker+static assets): web/index.html control room]
[Optional] Flutter web build → same Pages project
[Optional] HF Hub repo: TFLite/ONNX weights + dataset + Gradio demo Space (free, ZeroGPU)
```

### 5.2 Verified facts (current official docs)
**Hugging Face Spaces (2026):**
- SDKs: Gradio, Docker, static HTML. **Static Spaces are free**; **Gradio/Docker Spaces now require a paid plan to create** (PRO $9/mo personal; free accounts limited to 2 ZeroGPU Gradio Spaces).
- Docker Spaces can run arbitrary Dockerfiles → **our containerized FastAPI backend deploys nearly as-is** (expose `app_port`, run as UID 1000 user, non-root `--chown` copies).
- Free CPU Basic: 2 vCPU, 16 GB RAM, 50 GB disk. **Sleeps after inactivity** (cold start; wake on request or manual restart; paid hardware never sleeps).
- Persistence: disk wiped on restart → attach Storage Bucket or external DB (our Supabase path is correct; move in-memory AUDITS_STORE/TASKS_STORE to Supabase — already a known limitation).
- Networking: outbound only ports 80/443/8080. Secrets via Space Settings. Custom domains (CNAME → `hf.space`) = PRO feature; otherwise embed at `<user>-<space>.hf.space`.
- HF Hub itself is free for hosting weights/datasets/model cards — good for "model published on Hugging Face" credibility and for the PPT references slide.

**Cloudflare (2026):**
- **Pages:** still GA, free plan (500 deploys/mo, unlimited bandwidth, unlimited requests for static) — direct-upload the current 83 KB `web/index.html` dashboard unchanged. Cloudflare now recommends **Workers with Static Assets** for new full-stack projects (same static hosting + API routes in one deploy; SPA mode via `not_found_handling`).
- **Workers (JS/TS):** free 100k req/day — perfect as reverse proxy in front of the HF Space: hides the `hf.space` URL and all API keys, adds CORS/headers, relays `/ws/control-room` WebSockets, response caching, and a cron trigger to keep the Space awake before demos.
- **Python Workers:** first-class now (FastAPI listed as supported package) BUT they run in a Pyodide sandbox — **opencv-python-headless / ai-edge-litert native wheels will NOT run there**. Keep heavy CV in the Docker Space; use Python Workers only if we wanted light logic.
- Note: the SEVA DTU portal itself runs on Cloudflare — stack alignment is a nice Q&A point.

### 5.3 Cost options
| Option | Backend | Cost | Notes |
|---|---|---|---|
| A (recommended for demo) | HF Docker Space (PRO) + CF Pages + CF Worker + Supabase free | **$9/mo** | Global CDN, judges' credibility, no servers; keep-alive cron; cold-start mitigation |
| B (cheapest always-on) | New Vultr/Hetzner mini VPS + same Caddy compose from backup | ~$5–6/mo | Zero cold start, full control; no HF glamour |
| C (fully free) | Render/Railway free tier backend (512 MB, spins down) + Pages + Supabase | $0 | 512 MB may be tight for OpenCV+litert; sleep delays |
| Training GPU | HF paid Spaces hourly ($0.40–0.60 T4) or local MSI (YOLO11n CPU/DirectML 1.5–2 h) | ~$0 local | Local training of nano model is entirely feasible per training doc |

### 5.4 Redeploy checklist (when we proceed — not done now)
1. Create new Supabase project → run `docs/database/…schema.sql` → new URL + publishable key.
2. Provision backend (HF Docker Space via `vps-files/` mirror or new VPS) → set secrets `GEMINI_API_KEY` (was empty!), `SUPABASE_URL/ANON_KEY`.
3. Deploy dashboard: CF Pages direct-upload of `web/` (or Workers static assets).
4. Optional CF Worker proxy at `api.<domain>` → backend; update `app_config.dart` `vpsBaseUrl` + Supabase keys → rebuild APK.
5. Re-run acceptance: `python scripts/test_full_vps_acceptance.py` (8/8), salt/sugar/unknown demos, `flutter test`.

---

## 6. "TRAIN THE MODEL MORE" — WHAT'S FEASIBLE (from our own docs)

- **Current model:** YOLOv8n 6.19 MB TFLite, 4 locked classes (`0 pdp, 1 barcode, 2 nutrition_table, 3 coin`). Any retrain MUST keep this class mapping to avoid code changes.
- **Plan already written** (`SIH26034_YOLO11_BARCODE_TRAINING…`): YOLO11n fine-tune on Roboflow barcode dataset (~1,200 imgs, diverse glare/blur/angles) on the MSI laptop — DirectML (RX 5500M) or safe CPU path (Ryzen 5 5600H, 30–50 epochs ≈ 1.5–2 h) → export INT8 TFLite (~3.1 MB, needs calibration data) / ONNX opset-12.
- **Known accuracy levers from our research notes:** negative samples (shadows, manhole-style false-positive analogues, unrelated packaging) reduce FP; more epochs + correct labels beat threshold fiddling; retrain from scratch when adding data classes.
- **Swap-in procedure is documented** in `MODEL_CARD.md`: replace in all 3 locations (backend/models, mobile/assets/models, cv/models) + re-hash + update thresholds if needed (Dart service + backend main.py constants).
- **Also honest for SEVA:** keep "measurement uncertainty ±0.30 mm", weights entered by officer, ₹10-coin-only calibration — model only detects/locates; it never "measures mass".

---

## 7. "MAKE APP & DASHBOARD CRAZIER" — IMPROVEMENT INVENTORY (state of current assets)
Current app is feature-complete for SIH demo (16-section audit, RBAC, offline drafts, WebSocket live sync, heatmap). Upgrade candidates (nothing built yet):
- **Dashboard:** it's a single 83 KB static HTML — candidates: live WebSocket ticker polish, trend charts (audits/day, violation mix), repeat-offender league table, district heatmap drill-down, one-click PDF dossier export, model-version badge, login-protected mode.
- **Backend:** move in-memory AUDITS/TASKS stores → Supabase (fixes restart data loss), add pagination, add per-audit PDF renderer, add COOP/COEP headers when serving web app, structured logging.
- **App:** fresh Material-3 theming already gov-professional; candidates: scan-progress skeletons, haptic/voice-guided capture flow, batch mode for a shelf of products, offline queue hardening (IndexedDB-style vault already exists as draft vault).
- Constraint reminder (AGENTS.md): keep government-professional identity — no neon/emoji/cartoon UI even when "crazier".

---

## 8. GAPS / RISKS / DISCREPANCIES FOUND
1. **DEAD infra:** VPS + Supabase gone (see §3.4). APK currently points to dead URLs — must rebuild after redeploy.
2. **SEVA deadline:** Stage-II ends **11 Oct** — deck must be finished this week; Stage-III (Build) starts 12 Oct — aligns perfectly with redeploy + retrain schedule.
3. `AGENTS.md` names `LEGAL_METROLOGY_PACKAGING_AUDITOR_SIH26034_v7.md` and `SIH26034_FLUTTERFLOW_APP_BUILD_PROMPT.txt` as sources of truth — **neither file exists on disk**; the v7 legal content lives in `SIH2026_MASTER_LEGAL_METROLOGY_COMPLIANCE_BLUEPRINT.md`. Update AGENTS.md or restore filenames to avoid future-agent confusion.
4. Backup `.env` had empty `GEMINI_API_KEY` (Vertex test used compose default) — obtain a real key before claiming AI-extract features.
5. Team ID digits partially OCR-garbled — confirm exact IDs inside the SEVA portal.
6. Many untracked files in git (research docs, backup zip) — commit or `.gitignore` them when work resumes.
7. Portal notice says signup opens "once official problem statements are released" while both registrations show SUBMITTED — confirm email/team dashboard shows the entry as active for Stage-II.
8. pptr.pdf/zip contain the *other* team's (Pashu360) SEVA context — don't mix decks; both use the same 22-slide template.

---

## 9. RECOMMENDED ACTION PLAN (SEVA-deadline-aware; nothing executed yet)
| # | Action | When |
|---|---|---|
| 1 | Build the 22-slide SEVA deck for Legal Metrology (exact template, flowcharts inside content placeholders, Calibri/blue theme untouched) — content sources: §4.4 inventory | **Now → 8 Oct** (buffer before 11 Oct Stage-II close) |
| 2 | Redeploy backend + dashboard (Option A HF+Cloudflare or Option B mini-VPS), create new Supabase, rebuild APK | 4–12 Oct (parallel) |
| 3 | Retrain model (barcode/nutrition-table accuracy pass with negative samples) → re-export INT8 TFLite → swap 3 copies + hash update | After Stage-II shortlist (Stage-III window Oct 12+) |
| 4 | App/dashboard upgrades for Stage-III/IV demos; real field validation (shops/mandis near Faridabad) → evidence for Validate & Test stage | Oct 12 – Nov 19 |
| 5 | Final report + jury prep (Stage-V) | Nov 20–26 |

---

## 10. ADDENDUM — FOLLOW-UP VERIFICATION (03 Oct 2026)

### 10.1 APK build readiness — ALL PRESENT, 2 quick fixes needed
| Requirement | Status |
|---|---|
| Flutter SDK 3.47.2 (same version as original build) | ✅ `C:\Users\aryan\AppData\Local\Programs\flutter\bin\flutter.bat` |
| JDK 17 (Microsoft OpenJDK 17.0.20.1, JAVA_HOME set) | ✅ matches `app/build.gradle` Java 17 target |
| Android SDK 35.0.0 | ✅ via winget at `Google.PlatformTools…` (path in `mobile/android/local.properties`) |
| Android project (`mobile/android/`) | ✅ complete: gradlew + wrapper (gradle 8.4/8.14 caches), settings.gradle, `app/build.gradle` (compileSdk 36, minSdk 24, targetSdk 34, namespace `gov.in.legalmetrology.auditor`), MainActivity.kt, manifest, launcher icons |
| Release signing | ✅ `signingConfig signingConfigs.debug` — release APK is debug-signed, so **no keystore was ever at risk**; rebuilds install seamlessly |
| Model asset registration | ✅ `pubspec.yaml` bundles `assets/models/yolov8n.tflite`; pubspec.lock present |
| ⚠️ Fix #1 | `cmdline-tools` component missing (flutter doctor) — install via Android Studio or CLI-tools zip |
| ⚠️ Fix #2 | Accept licenses: `flutter doctor --android-licenses` |
| Rebuild command | `cd mobile; flutter clean; flutter pub get; flutter build apk --release --android-skip-build-dependency-validation` |
| Config to swap on redeploy | `app_config.dart`: `vpsBaseUrl`, `supabaseUrl`, `supabaseAnonKey` (defaults are the dead ones) — or pass `--dart-define` |

### 10.2 Full model/training-data inventory (everything that exists)
**Weights (all found):**
- `C:\Users\aryan\OneDrive\Documents\resource\best (3).pt` — 6.25 MB PyTorch checkpoint, SHA-256 `91b7101f…800806` (== HF-bucket `best (2).pt`) — **the retrainable base**
- Same folder: `best_float16.tflite` + `yolov8n.tflite` (byte-identical, SHA `fed290ec…cb84e` = deployed model), `dataset.yaml`, `SHA256SUMS.txt`, `MODEL_FP16_FP32_TEAM_REPORT.md` (23.5 KB — authoritative per-class audit), `SIH26034_FINAL_APP_INTEGRATION_DEMO_PROMPT.txt`
- `best_float32.tflite` (12.29 MB, SHA `0501857…`) — lives in HF bucket `crazylemonade/storage`, not local (non-recommended artifact)

**Training pipeline (in `Downloads\cv_training_package.zip`, 109 MB, Sep 10 = latest):**
- 15 Python scripts: `prep_master.py` (4-class master builder), `composite_v1/v2_mass/v3_photo/v4_off.py`, `gen_barcodes.py`, `fetch_openfoodfacts.py`, `split_dataset.py` (session-grouped, leakage-safe), `validate_labels.py`, `build_manifest.py`, `intake_validate.py`, `organize_sources.py`, `prep_demo_dataset.py`, `coin_geo_scan.py`, `colab_setup.py`
- Colab notebook `SIH26034_demo_coin_training_colab.ipynb` (pins Ultralytics 8.4.80, FP16-only export guard, TFL3/constant-count verification, SHA printing) + `COLAB_START_HERE.md` + `FP16_EXPORT_FIX.md` — **training ran on free Colab GPU; retrain is free again**
- Shell: `train_stage1.sh`, `train_stage2.sh`, `export_tflite.sh`, `eval.sh`, `restore_package.sh`
- Docs: `TRAINING_REPORT.md`, `DATASET_STATE.md`, `ANNOTATION_SPEC.md`, `ACCEPTANCE_CHECKLIST.md`, `DATA_INTAKE.md`, `RESEARCH.md`, `SOURCING_NOTES.md`, `HF_BUCKET_INTAKE_20260910.md`, `USER_SESSION.md`
- Earlier/snapshot packages: `cv_training_package 1.zip` (87 MB, has augmented train_v1), `cv_training_package1.zip` (46 MB), `cv_training_package12.zip` (36 MB), `cv_training_package (1)1.zip` (90 MB) — supersets/subsets; **use the 109 MB Sep-10 one**
- `dataset_research_first_batch.zip` (20 MB) — coin references (₹10 2005/Wikipedia), placement plan, salt-packet candidates, generated positives + **hard-negative set** (circular logos, trust seals), manifests

**Master dataset recipe (per report §3, builder output 1,952 imgs: train 1,717 / val 142 / test 93, labels CLEAN):**
- 183 real ₹10 coin photos · 621 coin-on-packet composites (aug v1/v3/v4) · 299 real barcode images (653 repaired boxes, license `UNVERIFIED-WEB-REVIEW` ⚠) · 130 synthetic EAN barcodes · 453 Open Food Facts nutrition panels · 106 OFF packet images · ~50 real packet photos (salt/noodles/sugar/other) · 130+ hard negatives (₹1/₹2/₹5 coins, bottle caps, round logos, surfaces) · 156 user phone photos (session 2026-09-10, train-only, manifest JSON)

**Current model quality (authoritative, held-out 93 @ conf 0.25):**
- coin **P 0.952 / R 0.952** (strong; stable 0.20–0.50; 9/12 detected in phone sanity, 0 FP on 7 no-coin)
- barcode **P 0.854 / R 0.976** (strong; decode via ZXing separately)
- nutrition_table **P 0.500 / R 0.323 — WEAK, not production-ready** (report verdict)
- pdp 2/2 but only 2 test objects — under-tested
- Aggregate: mAP50 0.801, mAP50-95 0.680 · FP16 ≈ FP32 everywhere · ~72 ms x86 XNNPACK
- Known failure files: `user_046`, `user_106`, `user_114` (visible coins missed)

**Documented retrain priorities (report §15):**
1. Coin hard-positives: label real failures (low-contrast bronze, coin on round printed graphics, packet-edge, oblique, small, glare/blur)
2. Nutrition: label real Maggi/sugar back photos; add folded/glossy/angled panels; consider dedicated nutrition detector; Gemini/OCR fallback in meantime
3. PDP: build 20–50 unseen-packet test session
4. Independent rehearsal: new room/phone/lighting + ₹1/2/5/20 negatives + caps/logos, keep out of training until metrics recorded

**Why it underperforms in the field (root cause):** coin class is dominated by synthetic composites (621 synth vs 183 real); nutrition learned from web-quality OFF panels, not phone photos; pdp barely tested. Fix = capture real phone sessions (pipeline already auto-labels by filename: `front→pdp`, `back→nutrition_table(+barcode)`, `coin→coin`, `nocoin→hard negative`) and re-run `prep_master.py` → train_stage1/2 → export_tflite on free Colab.

**Licensing notes (report §16):** Ultralytics = AGPL-3.0 (demo OK; commercial needs license); 299-image barcode source is license-unverified — replace for clean provenance if SEVA demands it.

### 10.3 Login wiring (for "make login working")
- **Mobile app**: auth is DIRECT-TO-SUPABASE (`supabase_service.dart`; register = INSPECTOR only; profiles table). New Supabase project + run `docs/database/…schema.sql` + update `app_config.dart` keys → mobile login/register fully working, no backend needed.
- **Web dashboard**: login calls `${API_BASE}/api/auth/login` + `/api/auth/register` on the BACKEND (in-memory store — admin account lives in backend RAM, lost on restart). Dashboard therefore requires a running backend; longer-term option is rewiring to Supabase auth.
- The 3 items that must change before any APK rebuild: `vpsBaseUrl` (new backend), `supabaseUrl` + `supabaseAnonKey` (new project).

### 10.4 Free-tier verdict (2026, verified)
| Path | Cost | Runs what | Caveats |
|---|---|---|---|
| **Oracle Cloud Always Free** (Ampere A1: 4 OCPU, 24 GB RAM, 200 GB) | **₹0 forever** | Entire compose stack (backend+Caddy+dashboard) — same as old VPS but 4× RAM | Card needed for verification (no charge); home-region capacity can be scarce; idle instances may be reclaimed — keep-alive recommended |
| Render / Koyeb free container | ₹0 | FastAPI backend | 512 MB RAM (tight w/ OpenCV+litert), sleeps after idle → 30–60 s cold start |
| HF Docker Space | $9/mo (PRO required to create) | Backend, polished | sleeps on free CPU; PRO = no sleep + custom domain |
| **No-backend demo mode** | ₹0 | APK runs fully on-device (bundled TFLite + ML Kit OCR + on-device calibration; RealScanEngine falls back automatically when VPS unreachable). Supabase free = login + DB + history. Dashboard optional/deferred. | No live control-room during demo |
| HF free extras | ₹0 | Static Space for dashboard, Hub repo for weights/dataset/model card, 2× ZeroGPU Gradio demo Spaces | Gradio-only for free GPU |
| **Retraining** | ₹0 | Google Colab free GPU (this is how v1 was trained — notebook included) | Session limits |
| Supabase free | ₹0 | Auth + Postgres + storage for prototype | 500 MB DB, 50k MAU — ample |

**Bottom line:** a genuinely ₹0 stack exists (Oracle ARM VPS + Supabase free + Colab retraining + HF Hub for artifacts). The minimum-effort SEVA demo can even run backend-less on-device. The $9 HF PRO route is only if you want the HF-hosted backend story.

---
*Research artifacts produced: team form OCR text, PPTX structure dump, Pashu360 context extract (in `%TEMP%\opencode`). Nothing in the repo was modified.*

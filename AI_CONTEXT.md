# 🤖 AI CONTEXT — READ THIS FIRST
> Purpose: if you are an AI assistant (or a new developer) picking this project up fresh,
> this single file gives you the complete project state, history, architecture, constraints
> and conventions. Read it fully before changing anything.
> Companion files: `README.md` (overview), `infra/worker/worker.js` (live backend source),
> `docs/` (submission documents), `decks/` (presentation material).

# SEVA FIRST 2026 — Complete Recovered Project Context

> **Project:** Team Outliers — Legal Metrology Packaging Auditor  
> **Prepared from:** `seva-2026-project-research-report.json` (1,116 messages; approximately 40 MB)  
> **Source session period:** 3–5 October 2026  
> **Report generated:** 5 October 2026  
> **Status:** Deep reconstruction of the chat, tool results, build/test summaries, research, deployment work, bugs, decisions, deliverables, and unfinished items.

---

## 0. Important security and accuracy note

The source chat contains plaintext infrastructure secrets, API tokens, database keys, temporary-server credentials, account credentials, personal addresses, phone numbers, dates of birth, and email addresses. This report intentionally **does not reproduce those secrets or unnecessary personal data**.

Treat every credential pasted into the original chat as compromised and rotate it, including:

- Cloudflare API tokens;
- Hugging Face access token;
- Modal tokens for all workspaces/accounts;
- Supabase secret/service key and publishable key if desired;
- temporary VPS password;
- dashboard demo passwords;
- any password embedded in deployment scripts.

A Supabase **secret/service key must never be compiled into a mobile APK**. The chat’s emulator build command did this to make Storage uploads work; it is unsafe for any distributed build. Replace it with authenticated uploads through Row Level Security, a signed-upload endpoint, or a server/Edge Function.

Some statements evolved during the session. This document distinguishes:

- **Verified:** supported by a test result or inspected file;
- **Implemented:** code/deployment was reported as changed;
- **Claimed/needs re-verification:** reported in chat but should be re-tested from the current repository;
- **Temporary:** depended on an ephemeral service or in-memory state.

---

## 1. Executive summary

The recovered project is an Android-first legal-metrology inspection system for packaged commodities. An inspector captures package faces, uses a ₹10 coin as a 27.00 mm reference, reads labels and barcodes, evaluates statutory declarations, records officer-entered weight/price, generates a 16-section audit, seals evidence with hashes, uploads photos, and synchronizes the result to a browser control-room dashboard.

The project began as **SIH26034 Legal Metrology Packaging Auditor** and was rebranded in the UI as **“Packaging Auditor • SEVA 2026.”** Team Outliers submitted it to the SEVA FIRST Innovation Challenge 2026 in the Diploma & Higher Education / National Level category.

The initial recovered application was much less real than its UI implied:

- mobile detection was filename-based and returned hardcoded boxes;
- OCR and barcode results were fabricated from known products;
- backend measurements used fixed pixel fixtures rather than actual OCR text boxes;
- several statutory sections were hardcoded PASS;
- the old VPS and old Supabase project were dead.

During the chat, the system was substantially rewritten and repeatedly tested:

- real TFLite preprocessing/inference code was added;
- real ML Kit Latin and Devanagari OCR was integrated;
- real EAN-13 scanning was added;
- hardcoded PASS sections were replaced with data-derived statuses;
- empty weight and price fields block report generation;
- manual steel-ruler measurement mode was added;
- side/top capture and “MRP not printed” failure flows were added;
- Supabase Storage evidence uploads were implemented;
- a full-screen dashboard dossier, maps, consumer scans, photos, and real-data cards were implemented;
- a 22-page image-rendered SEVA submission PDF was produced and visually QA’d.

The best documented end-to-end test produced a new audit with two evidence photos, no demo data, a full report, and dashboard synchronization. A later test also verified retailer-address propagation and geocoded mapping.

The remaining critical issues are security, persistence, real-ARM validation, model quality, and architecture cleanup. In particular, the Supabase schema was not confirmed applied, some audit data remained in backend memory, the mobile secret-key approach is unsafe, and the on-device TFLite path was not conclusively validated on a physical ARM phone in the final state.

---

## 2. Source-session metadata

| Field | Recovered value |
|---|---|
| Session title | SEVA 2026 project research & report |
| Session ID | `ses_efec36d19ffepGWvWJ5Od4aScs` |
| Project ID | `ec3d681d37243818bbb301452dead8d0f7e88ff2` |
| Original directory | `C:\Users\aryan\Documents\farm` |
| Session messages | 1,116 |
| User messages | 29 |
| Assistant messages | 1,087 |
| Session created | 3 October 2026 |
| Session updated | 5 October 2026 |
| Agent mode recorded | `build` |
| Session cost recorded | approximately USD 318.71 |
| Token metadata | 424,581,927 input; 431,187 output; 282,134 reasoning; 157,939,840 cache reads |

The JSON includes user attachments, Base64 file data, tool calls, code excerpts, OCR output, command output, reasoning, and final summaries. Binary payloads and private credentials are not copied into this report.

---

## 3. Project identity and problem statement

### 3.1 Product identity

- **Current public identity:** Packaging Auditor • SEVA 2026
- **Earlier identity:** SIH26034 Legal Metrology Packaging Auditor
- **Team:** Team Outliers
- **Institution:** J.C. Bose University of Science and Technology, YMCA, Faridabad
- **Participation category:** Diploma & Higher Education
- **Participation level:** National Level
- **Core domain:** Legal Metrology / packaged commodity compliance

### 3.2 Team registration recovered from the scanned form

The OCR recovered five members:

1. Rahul Kumar — Team Leader / Applicant
2. Aryan Singh — Member 2
3. Himanshi Jakhar — Member 3
4. Ajay Tewatia — Member 4
5. Vishwanath Sharma — Member 5

The registration was reported as **SUBMITTED** on 1 October 2026. The source includes a team ID and personal details; personal contact, address, identity, and birth information are omitted here.

A separate registration, **Kurien Innovation / Pashu360**, was also found in local files. It is a different project and must not be mixed into the Legal Metrology submission.

### 3.3 Problem the system addresses

Manual packaged-commodity inspection is slow and difficult to audit consistently. Statutory information may appear on the front, back, side, top, crimp, or a curved/glossy surface. Inspectors must verify declarations such as:

- product/common name;
- manufacturer/packer/importer details;
- MRP;
- net quantity;
- expiry/best-before where applicable;
- consumer-care details;
- barcode/GTIN consistency;
- language, contrast, legibility, and prohibited wording;
- unit sale price and price discipline;
- measurement tolerances and declaration heights;
- evidence integrity and location.

The system’s intended value is to turn a field capture into a repeatable, traceable, evidence-backed audit rather than an opaque manual checklist.

---

## 4. Recovered local assets and repository state

### 4.1 Main repository

The main repository was reported at:

```text
C:\Users\aryan\Documents\farm
```

Recovered Git state:

- branch: `master`;
- commit: `06d52bc`;
- complete Flutter Android project;
- FastAPI backend;
- static web dashboard;
- Supabase SQL schema;
- model and training documentation;
- deployment/test scripts;
- law/research blueprints.

Initial inventory reported:

- 48 Dart files and 16 mobile features;
- `backend/app/main.py` around 52.9 KB;
- `web/index.html` around 83.7 KB before later edits;
- approximately 20 deployment/test scripts;
- six test suites;
- law blueprint and SEVA/SIH planning documents.

### 4.2 Backup

Recovered backup sources:

```text
C:\Users\aryan\Documents\Legal-mythology\project-context
C:\Users\aryan\Documents\farm\VPS_BACKUP_2026-09-11.zip
C:\Users\aryan\Documents\farm\VPS_BACKUP_2026-09-11
```

Reported backup characteristics:

- ZIP: approximately 53.6 MB, 61 entries;
- unpacked: approximately 87 MB, 60 files;
- manifest verified;
- exact old VPS mirror;
- API snapshots;
- deployment guide;
- project context and research documents;
- APK and model files;
- proof images.

### 4.3 APK

Recovered release APK:

- package: `gov.in.legalmetrology.auditor`;
- size: approximately 61.8 MB in the backup;
- SHA-256: `a2d886bb48e999c7e7f0c13b559fcb0e71716a83e6906f1fdd52434eea1af3e2`;
- later builds were reported closer to 109 MB after adding native libraries, with split-per-ABI noted as a follow-up.

A separate `winr1.apk` was inspected and determined to be an unrelated React Native application, not the Legal Metrology app.

### 4.4 Model copies

Three equivalent TFLite copies were found:

- `yolov8n.backend-models.tflite`;
- `yolov8n.mobile-assets.tflite`;
- `yolov8n.cv-models.tflite`.

Each was reported as 6,188,144 bytes with SHA-256:

```text
fed290ec09774ef62754c3ea7c3751f1fe25e64bb055173d0076bddba09cb84e
```

Class order is frozen:

```text
0: pdp
1: barcode
2: nutrition_table
3: coin
```

The retrainable checkpoint `best (3).pt` was also found, along with FP16 and FP32 exports and checksum files.

### 4.5 Important project files mentioned

```text
mobile/lib/services/real_scan_engine.dart
mobile/lib/services/object_detection_service.dart
mobile/lib/services/ocr_service.dart
mobile/lib/services/barcode_service.dart
mobile/lib/services/coin_calibration_service.dart
mobile/lib/services/supabase_service.dart
mobile/lib/features/inspection/inspection_page.dart
mobile/lib/features/inspection/manual_measurement_sheet.dart
mobile/lib/widgets/custom_button.dart
mobile/lib/widgets/motion.dart
mobile/lib/routing/app_router.dart
mobile/lib/app/app_config.dart
backend/app/main.py
web/index.html
deploy/cloudflare/index.js
docs/database/SAFE_SCHEMA.sql
```

### 4.6 Reports generated during the session

The chat reports that the following Markdown reports were created in the Windows repository:

- `SEVA_FIRST_2026_RECOVERY_AND_RESEARCH_REPORT.md`
- `SEVA_FREE_INFRA_AND_SMOOTHNESS_RESEARCH.md`
- `SEVA_TEST_CAMPAIGN_REPORT_2026-10-03.md`
- `SEVA_SESSION_REPORT_2026-10-03_EVENING.md`
- `SEVA_UI_MOTION_AND_FAILURE_FLOWS_BLUEPRINT.md`
- `SEVA_POLISH_SPRINT_REPORT_2026-10-04.md`
- `SEVA_FIXES_SESSION_REPORT_2026-10-04_S2.md`
- `SEVA_FULL_RESEARCH_REPORT_2026-10-04.md`
- `SEVA_CONSUMER_SCAN_REPORT_2026-10-04.md`
- `SEVA_SESSION4_FIXES_REPORT_2026-10-04.md`
- `SEVA_SESSION5_FULL_DASHBOARD_REPORT.md`
- `SEVA_SESSION6_ON_DEVICE_SUPREME_REPORT.md`
- `SEVA_SESSION7_SIH_REMOVED_REPORT.md`

These files are referenced by the chat but are not embedded as separate workspace files in this reconstruction.

---

## 5. Initial architecture and the critical authenticity findings

### 5.1 Intended architecture

```text
Flutter Android app
  → package/coin/barcode detection
  → OCR and physical calibration
  → statutory rules engine
  → audit + evidence sealing
  → Supabase/FastAPI synchronization
  → Cloudflare-hosted control-room dashboard
```

### 5.2 What the original recovered code actually did

The deep inspection found major demo stubs:

1. **Mobile “object detection” did not load TFLite.**  
   It used filename checks and returned fixed boxes for names containing terms such as salt, sugar, package, or evidence.

2. **OCR did not read pixels.**  
   It fabricated blocks from a product registry and fixed templates.

3. **Barcode decoding was filename-based.**  
   Known filenames returned known GTINs.

4. **On-device coin calibration was synthetic.**  
   A ring ratio was hardcoded and tilt was inferred from aspect ratio.

5. **Backend measurement used fixed pixel heights.**  
   MRP, net quantity, and expiry measurements used fixed values multiplied by the current photo’s scale, so camera distance could flip results.

6. **Several statutory checks were hardcoded PASS.**  
   Observed values were invented even when the underlying evidence was unavailable.

7. **The two-photo, server-first flow was slow and brittle.**  
   It depended on network uploads, short timeouts, and cold starts.

This was the core explanation for inconsistent results and the feeling that the app would fail under judge scrutiny.

---

## 6. Model inventory, quality, and training data

### 6.1 Reported v1 metrics

The authoritative model report was summarized as:

| Class | Reported precision | Reported recall | Assessment |
|---|---:|---:|---|
| coin | 0.95 | 0.95 | strong on held-out data |
| barcode | 0.85 | 0.98 | strong |
| nutrition_table | 0.50 | 0.32 | weak |
| pdp | under-tested | under-tested | insufficient evidence |

Overall reported `mAP50`: approximately **0.801**.

### 6.2 Training dataset recipe

The recovered training package reportedly used approximately 1,952 images:

- 183 real coin images;
- 621 synthetic coin/package composites;
- 429 barcode images;
- 453 Open Food Facts nutrition-panel images;
- 130 hard negatives;
- 156 real phone photos.

The complete training package was reported in `cv_training_package.zip` and included:

- preprocessing and master-dataset scripts;
- synthetic composite generation;
- leakage-safe splitting;
- Colab notebook;
- Ultralytics 8.4.80 pinning;
- staged training shell scripts;
- TFLite export scripts;
- evaluation scripts;
- manifests, annotation specs, license logs, and reports.

### 6.3 Measured real-world behavior

The chat reports several distinct benchmarks:

- Existing salt evidence: barcode confidence around 0.887 and coin around 0.520, roughly 330 ms CPU processing.
- 97 Open Food Facts Indian front images: PDP detected in 72/97, approximately **74%**, with two coin false positives and about 322 ms average processing.
- User’s mixed Camera Roll set: initial coin detection figure of 33.5% was misleading because many images intentionally had no coin as hard negatives.
- Separate ₹10 close-up test: 183/183 detected, median confidence approximately 0.896.
- Other-denomination negatives: one false acceptance among 112 ₹1/₹2/₹5 images, about 0.9%.
- Bottle caps: 0/10 false accepts.

The main model weakness is **in-scene robustness**, not isolated close-up coin recognition.

### 6.4 Retraining priorities

1. **PDP/front-of-pack:** 200–300 real fronts across at least 20 Indian brands, varied glare, crumpling, distance, rotation, and background.
2. **₹10 coin in context:** real coin-on-package scenes, not pasted composites.
3. **Hard negatives:** ₹1/₹2/₹5/₹20 coins, round logos, seals, bottle caps, metallic rings.
4. **Nutrition panels:** real Indian back panels, including glossy, folded, curved, and angled packaging.
5. **Side/top/crimp views:** approximately 100+ examples where MRP or date is not on the front/back.
6. **Session-level split:** hold out complete products/sessions, not random images from the same package.
7. **Frozen class order:** preserve `pdp, barcode, nutrition_table, coin` for compatibility.
8. **Before/after benchmark:** rerun the 97-image and real-shop test sets after retraining.

### 6.5 ₹10-only defense-in-depth

The desired system must accept only the Indian ₹10 reference coin. The proposed/implemented logic combines:

1. model classification/hard-negative training;
2. bimetallic ring-ratio check;
3. expected 27.00 mm diameter check;
4. officer retry/manual fallback when uncertain.

### 6.6 Licensing cautions

- Ultralytics was identified as AGPL-3.0, which requires careful compliance for distribution/network use.
- An older 299-image barcode set had unclear licensing.
- Replace ambiguous datasets with properly licensed alternatives and preserve provenance.

---

## 7. Final intended mobile pipeline

### 7.1 On-device-first principle

The user’s final architecture rule was:

```text
On-device TFLite + ML Kit first
  → Cloudflare Worker fallback routing
    → healthy Modal backend
      → temporary VPS only as final fallback
```

The temporary VPS must never be a required production dependency.

### 7.2 Capture and analysis flow

1. User logs in or begins the appropriate inspection flow.
2. Inspector identifies a scheduled task or starts an unscheduled check.
3. Retailer/shop name and address are entered.
4. Barcode can be scanned in a barcode-shaped live viewport.
5. Photo 1 captures package/reference evidence.
6. ₹10 coin is detected and calibrated to 27.00 mm.
7. Photo 2 captures the principal display panel or complementary face.
8. Side/top/additional faces can be captured if declarations are missing.
9. ML Kit OCR runs on all captured faces.
10. Anchored extraction searches for MRP, net quantity, date, consumer-care details, and related declarations.
11. Officer enters measured weight and observed price; zeros/blanks are rejected.
12. Manual steel-ruler entry is offered when coin calibration is unavailable.
13. The rules engine produces PASS/FAIL/WARNING/BORDERLINE/CANNOT MEASURE statuses.
14. Evidence hashes and report metadata are generated.
15. Audit is locked, photos uploaded, and record synchronized.
16. Dashboard refresh/realtime flow displays the dossier and map.

### 7.3 MRP-on-side flow

When MRP is not detected, the designed bottom sheet offers:

- **Retake**;
- **Capture side/top face**;
- **Mark not printed**, which creates a Rule 6(1)(e) violation instead of silently passing.

For scale transfer on side faces, three options were proposed:

1. calibrate on a flat face and use a known package edge to transfer scale;
2. hold the ₹10 coin against the side for rigid packaging;
3. officer steel-ruler entry with attached evidence.

### 7.4 Borderline handling

A ±0.30 mm hysteresis zone was added so measurements near the legal threshold become **BORDERLINE — REVIEW** rather than unstable pass/fail flips.

### 7.5 Emulator versus real phone

- Android x86_64 emulator reportedly crashed during native TFLite inference.
- Emulator builds used `USE_ON_DEVICE_AI=false` and backend processing.
- Real ARM builds were intended to use `USE_ON_DEVICE_AI=true`.
- The chat includes proof that TFLite XNNPACK and ML Kit modules loaded, but the final on-device-first path still needs a clean, current, physical-ARM acceptance test before claiming full offline production readiness.

---

## 8. The 16-section audit

The deck-generation code exposed the final high-level audit list:

1. Product identity and GTIN
2. ₹10 reference calibration
3. MRP declaration and text height
4. Net quantity declaration
5. Fifth Schedule maximum permissible error
6. Manufacturer name and address
7. Rule 9 language compliance
8. Rule 11 net quantity requirements
9. Expiry / best-before
10. Fifth Schedule lot test
11. Rule 18(2) price discipline
12. Consumer-care details
13. Rule 9(6) banned words
14. Unit sale price
15. Section 36 compounding/enforcement outcome
16. Evidence hash chain

The rewrite reportedly removed zero-evidence hardcoded PASS outcomes. Where the system lacks reliable evidence, it should return WARNING, CANNOT MEASURE, or REQUIRE OFFICER REVIEW rather than fabricate compliance.

### Additional rules/research discovered

The research phase identified possible additions requiring legal verification before production use:

- Rule 6(10A) e-commerce transparency requirements;
- Jan Vishwas / improvement-notice graduated enforcement rather than a simplistic fixed compounding amount;
- IST/timestamp evidence requirements;
- dynamic law configuration and versioning.

Legal citations and penalty bands must be reviewed by a qualified legal-metrology expert before judges or field users are told they are authoritative.

---

## 9. Mobile UI/UX work completed in chat

### 9.1 Motion and visual polish

Reported additions:

- staggered entrances;
- press-scale interactions and haptics;
- count-up numbers;
- shimmer skeletons;
- verdict pop animation;
- error shake;
- Cupertino-style transitions;
- animated login and registration pages;
- password visibility toggle;
- breathing shield graphic;
- official-looking navy/gold visual language.

### 9.2 Navigation

- white three-dot popup replaced with a proper side drawer;
- drawer ultimately moved to the **left**, per user request;
- useless home back button removed;
- app starts at login rather than permissions onboarding;
- permissions are requested when first needed.

### 9.3 Home layout

Final reported home arrangement:

- navy hero card for **UNSCHEDULED CHECK**;
- two-column grid for **CONSUMER SCAN** and **MY TASKS**;
- SEVA 2026 branding;
- newly designed navy shield/gold scales/checkmark logo.

### 9.4 Consumer scan

A separate consumer entry point was built:

- live GS1/EAN-13 scanner;
- product lookup;
- same inspection pipeline;
- audit tagged `CONSUMER_SCAN`;
- separate dashboard section and filters;
- consumer badge in tables/cards.

### 9.5 Important mobile bugs fixed

- button taps swallowed by `GestureDetector` → replaced with `Listener` behavior;
- nullable router cast crash fixed;
- empty weight/price now blocks report generation;
- barcode marked PASS without a decoded barcode fixed;
- first-launch route changed to login;
- mock engine accidentally used in report generation replaced by real engine;
- fake SHA values replaced with hashes computed from actual photo files;
- address propagation fixed through six layers;
- timeouts increased for slow/cold backend calls;
- demo tasks/history fallback removed.

---

## 10. Dashboard/control-room state

### 10.1 Reported live URL

```text
https://legalmetrology-control-room.renu8059r.workers.dev
```

Availability should be checked again; this report does not assume the endpoint remains live indefinitely.

### 10.2 Implemented dashboard features

- login screen with loading/error feedback;
- quick demo access bypass;
- overview, triage, history, notifications/tasks, consumer scans;
- full-screen audit dossier;
- close button at top-left and ESC handling;
- all 16 audit sections;
- calibration and officer-entered measurements;
- evidence photo gallery and full-screen viewer;
- SHA-256 chain-of-custody information;
- GPS mini-map;
- central map and compliance pins;
- consumer/officer separation;
- PDF/share/escalate actions reported in UI;
- 15-second refresh;
- no-store HTML caching fix;
- compact responsive status tiles replacing stretched rows;
- real-data spotlight cards replacing DEMO 1/DEMO 2.

### 10.3 Mapping behavior

The emulator produced NULL GPS values. To preserve a useful demo, the dashboard geocodes the officer-entered retailer address using OpenStreetMap Nominatim and places a pin with the shop name above it.

A later verified example used:

```text
Modern Wholesale Mart, Sector 18
```

Audit `AUD-2026-880803` reportedly reached the dashboard with two photos and mapped shop labeling.

Geocoding must be cached and rate-limited, and Nominatim’s usage policy must be respected.

### 10.4 JavaScript failure and repair

The dashboard temporarily broke because an unescaped quote in `openPhotoModal` caused the entire script block to fail, leaving login/navigation functions undefined. Later fixes included:

- clean script reconstruction;
- syntax validation with Node;
- verification that 12 functions were defined;
- verification of 10 sidebar actions.

### 10.5 Demo access warning

Quick Demo Access and hardcoded demo credentials are acceptable only for a controlled prototype. They must not exist in a production enforcement dashboard.

---

## 11. Backend, API, and data layer

### 11.1 FastAPI capabilities reported

Recovered endpoints/features included:

- health checks;
- login/register and RBAC;
- dashboard statistics;
- audit listing/detail;
- audit synchronization and WebSocket broadcast;
- tasks and assignment;
- notifications;
- repeat-offender aggregation;
- dynamic law configuration;
- product lookup with Open Food Facts fallback;
- e-commerce image audit;
- optional semantic extraction proxy.

### 11.2 Data persistence

A recurring limitation is that backend audit/task stores were in memory. Restarts could erase history.

The intended persistent source was Supabase, but the final chat state still said the SQL schema had not been confirmed applied. The safe schema file was:

```text
C:\Users\aryan\Documents\farm\docs\database\SAFE_SCHEMA.sql
```

Earlier schema attempts failed because:

- a policy already existed;
- later, `profiles` did not exist;
- drop-policy commands assumed tables existed.

The final script reportedly used guarded `DO $$ ... EXCEPTION WHEN undefined_table ...` logic and `DROP TABLE IF EXISTS ... CASCADE`. It still needs to be reviewed before running because destructive drop/recreate behavior can erase data.

### 11.3 Supabase Storage

A public bucket named `evidence` was created. The chat verified two-photo uploads and HTTP 200 reads for audits such as `AUD-2026-536989`.

Current design issue: uploads were made using a privileged secret embedded in the app build. Replace this before distribution.

Safer design:

1. authenticate mobile users with Supabase Auth;
2. create restrictive RLS policies scoped to the authenticated inspector/audit;
3. upload using the user session token, or request a short-lived signed URL from a trusted server;
4. keep the service-role/secret key only server-side;
5. make the bucket private and serve signed read URLs where practical.

---

## 12. Infrastructure and deployment history

### 12.1 Dead original infrastructure

- Old Vultr VPS: `139.84.147.19` — reported dead/timeouts.
- Old Supabase project — DNS no longer resolved.
- Gemini/Vertex key in backup — empty.

### 12.2 Temporary test VPS

A separate temporary VPS at `139.84.166.142` was used for testing and fallback. It was explicitly considered disposable and must not be a production dependency.

### 12.3 Cloudflare

Cloudflare Worker served several roles:

- static dashboard;
- API proxy;
- backend routing;
- keep-alive/health checks;
- browser detector asset.

The reported free limit was 100,000 requests/day, with project traffic far below that during testing.

### 12.4 Modal

Multiple Modal workspaces were deployed. One became disabled after its small credit was exhausted; two were reported healthy. The Worker was modified to retry when a backend returned 5xx or a Modal-disabled 404.

Performance after Mumbai routing and more CPU was reported as:

- cold call around 7.2 seconds initially;
- warm median around 1.89 seconds after optimization;
- 100/100 sequential requests successful;
- 60/60 burst requests successful.

Important cautions:

- keeping a high-CPU Modal container warm continuously was estimated as expensive and was removed;
- using multiple accounts to pool trial credits may violate service terms and is not a reliable architecture;
- Modal should be one optional fallback, not the primary business continuity plan.

### 12.5 Hugging Face

Two different HF approaches appeared:

- Docker Spaces were researched but may require a paid plan depending on current account/platform policy;
- a free ZeroGPU Gradio Space was later deployed and verified.

Reported live Space:

```text
https://crazylemonade-legal-mythology.hf.space
```

Fixes needed for that deployment included:

- Gradio 6 compatibility;
- `ssr_mode=False`;
- removal/update of deprecated flagging parameters;
- at least one `@spaces.GPU` function to satisfy ZeroGPU runtime requirements.

The ZeroGPU path worked but was measured around 8.4 seconds per call and is better as a public demo/fallback than a field-scanning backend.

### 12.6 Free-hosting conclusion

The viable low-cost design is:

- offline/on-device scan for critical field work;
- Cloudflare for static dashboard and routing;
- Supabase for auth, relational persistence, Storage, and optional realtime;
- one compliant serverless/container backend only for operations that truly require it;
- no keep-alive abuse or dependence on expiring trial credits;
- demo warm-up before judging.

---

## 13. Testing evidence recovered from the chat

### 13.1 Automated tests

- Flutter suite: **37/37 passing** repeatedly reported.
- Initial live VPS external battery: **23/23 passing**.
- Modal acceptance: **9/9 passing**.
- Cloudflare edge-to-Modal acceptance: **15/15 passing**.
- Dashboard structure checks: all reported passing after repairs.

### 13.2 End-to-end mobile test

One documented emulator flow produced:

- live task/unscheduled inspection;
- ₹10 calibration: approximately 193.3 px → 0.13966 mm/px;
- ring ratio around 0.60;
- barcode `8901725016838`;
- officer entries: 998.4 and ₹28.00;
- report `AUD-2026-415044`;
- 16 Passed / 0 Failed → Compliant;
- two photos uploaded with HTTP 200;
- dashboard dossier visible;
- zero demo audits in that test state.

### 13.3 Address/map test

A later test produced:

- audit `AUD-2026-880803`;
- retailer address propagated end to end;
- two photos;
- dashboard map pin via address geocoding;
- shop label above marker.

### 13.4 Other audit IDs mentioned

The chat also referenced:

- `AUD-2026-766274` — 19 passed / 0 failed / 1 warning;
- `AUD-2026-463206` — lock/sync timeout fix verification;
- `AUD-2026-536989` — two evidence photos live;
- `AUD-2026-364533` — dashboard photos;
- `AUD-2026-014154` — on-device-supreme session test;
- `AUD-2026-880362` — sync test.

These are session evidence identifiers, not guaranteed durable records because backend persistence was not fully completed.

### 13.5 Known test caveats

- Most UI automation was on an x86_64 emulator, not a production ARM phone.
- The emulator used backend inference because TFLite native inference crashed.
- Some reported “on-device” proof confirms module loading/preprocessing rather than a full final ARM scan.
- In-memory backend resets can invalidate historical dashboard evidence.
- A successful demo does not establish legal or statistical validity.

---

## 14. SEVA FIRST 2026 competition context

The research identified the challenge as the SEVA FIRST / Rashtriya Youth Innovation Challenge 2026, coordinated for the region through DTU and associated with a reported ₹2 crore prize pool.

Recovered stage timeline:

| Stage | Dates reported in chat |
|---|---|
| Ideate/submission | completed by 1 October 2026 |
| Screening | 2–11 October 2026 |
| Build & Evaluate | 12 October–10 November 2026 |
| Validate & Test | 11–19 November 2026 |
| Final selection | 20–26 November 2026 |

Dates should be checked against the currently official portal before submission.

---

## 15. Final 22-page SEVA PDF

### 15.1 Evolution

1. The official 22-slide PowerPoint template was parsed.
2. A first editable PPTX/PDF was created while preserving the template.
3. The user rejected it as too sparse.
4. Five SIH winning decks were downloaded and visually studied for flowchart density and presentation patterns.
5. A custom PIL image-rendering engine generated all 22 slides as high-resolution images.
6. The images were assembled into a PDF.
7. Multiple visual-QA passes fixed overlaps, empty areas, symbols, table sizing, logos, and flowchart layout.

### 15.2 Winning-deck references studied

The session downloaded examples including:

- GeoGuards rockfall prediction;
- TransitMind metro solution;
- KnitKraft;
- GreenSort AI;
- Sehat Sathi.

Observed design patterns included:

- section badges;
- dense but grouped information cards;
- colored process arrows;
- architecture lanes;
- KPI cards;
- feasibility quadrants;
- comparison tables;
- benefit/impact visualizations;
- compact references.

### 15.3 Final reported file

```text
C:\Users\aryan\Documents\farm\docs\seva\SEVA_FIRST_2026_Team_Outliers.pdf
C:\Users\aryan\Downloads\SEVA_FIRST_2026_Team_Outliers.pdf
```

Final reported properties:

- 22 pages;
- 16:9 page dimensions, about 1056 × 593.76 points;
- final size approximately 6.6 MB;
- image-based pages, not editable PowerPoint shapes;
- official logos and general template identity retained;
- dense project content, legal tables, costs, TRL, Gantt, novelty, and flowcharts;
- visual QA completed across all slides.

### 15.4 Recovered official slide titles 1–14

1. SEVA FIRST Innovation Challenge 2026
2. Team Details
3. Detailed Problem Statement
4. Evidence / Data / Survey / Interviews
5. Existing Solutions and Limitations
6. Proposed Technical Solution
7. Conceptual Architecture
8. Working Principle
9. Preliminary Calculations / Simulation
10. Estimated Cost
11. Expected Beneficiaries
12. Initial Development Plan
13. Evidence of User / Problem Interaction
14. 75-Day Work Plan

The remaining slides were populated in the generated PDF, but their exact official title text was not fully exposed in the retained chat output. Later QA clearly referenced content on implementation status, validation matrix, BOM/cost, measurements, standards/prior art, and references.

### 15.5 Final deck status

The user’s final request was “complete the left ppt work.” The assistant copied the rebuilt PDF to Downloads and verified that it had 22 pages of equal dimensions. No final natural-language completion message was emitted after that tool call, but the file operation itself succeeded according to the source log.

---

## 16. Branding and assets

A new logo was created and used in the app/dashboard:

- navy shield;
- gold scale of justice;
- checkmark motif.

Reported files:

```text
web/logo_master.png
web/logo_512.png
web/logo_192.png
web/logo_96.png
mobile/assets/logo/app_logo.png
```

The UI was rebranded from SIH26034 to SEVA 2026 across the app, dashboard, login, drawer, onboarding, config, manifest, and tests. Search the repository again before release to ensure no stale SIH26034 text remains in generated files or comments visible to users.

---

## 17. Research ideas awaiting or receiving confirmation

The session researched “wow” features. The user approved **Consumer QR Verification / Scan & Verify**, which was implemented.

Other ideas were researched but not clearly approved for implementation:

- blockchain evidence anchoring;
- AI risk prediction for inspection routing;
- AR declaration overlays;
- graduated improvement notices;
- e-commerce transparency checks;
- richer repeat-offender analytics.

Do not claim these as implemented unless current code proves otherwise.

---

## 18. Contradictions and resolved interpretation

### 18.1 “No on-device model” versus “on-device supreme”

Both statements refer to different moments. The recovered app initially had no real on-device inference. Later code added a real pipeline. However, the final state was fully tested mainly with backend inference on the emulator. Treat physical ARM offline inference as **implemented but requiring final verification**.

### 18.2 “₹0 stack” versus trial-credit dependence

Cloudflare/Supabase/free demo components can cost ₹0 at prototype scale, but Modal trial credits and multiple accounts are not a durable foundation. The truly durable cost-minimizing feature is on-device inference.

### 18.3 “Dashboard fully persistent” versus in-memory backend

Photos were persistent in Supabase Storage, but audit records could still live in in-memory backend storage until the Supabase schema and record-writing path were fully applied. Therefore the dashboard was functionally live but not fully durable.

### 18.4 HF Docker Space versus ZeroGPU

Docker and ZeroGPU/Gradio have different eligibility and pricing rules. A statement that free Docker creation was unavailable does not conflict with a later working ZeroGPU Gradio Space.

### 18.5 “All rules real” versus legal accuracy

The rules engine was rewritten to derive status from data rather than hardcoded PASS. That does not prove every legal interpretation, threshold, penalty, or citation is correct. Legal review remains required.

---

## 19. Highest-priority risks

### P0 — Security

1. Rotate all leaked credentials.
2. Remove Supabase secret/service key from Flutter build variables and binaries.
3. Remove passwords from scripts and repository history.
4. Disable hardcoded login and quick bypass outside demo mode.
5. Make Storage private or tightly RLS-controlled.
6. Run secret scanning on the full Git history and generated artifacts.

### P0 — Persistence

1. Review and apply a non-destructive Supabase migration.
2. Persist audits, tasks, notifications, and evidence metadata.
3. Verify restart recovery.
4. Add database backups/export.

### P0 — Real-device proof

1. Build ARM release with `USE_ON_DEVICE_AI=true`.
2. Test on the intended physical POCO/Xiaomi phone.
3. Run airplane-mode scans.
4. Verify TFLite output, OCR, barcode, calibration, manual fallback, hashing, and later synchronization.
5. Capture logs, latency, battery, and crash evidence.

### P1 — Model quality

1. Collect real shop data with consent.
2. Label sessions carefully.
3. Retrain and benchmark on unseen packages.
4. Calibrate confidence thresholds.
5. Test ₹10-only rejection and round-logo false positives.
6. Validate side/top views and low-light/glare behavior.

### P1 — Legal integrity

1. Have a legal-metrology expert review every section.
2. Version law configuration by effective date.
3. Remove overconfident penalty/compounding claims.
4. Preserve officer override/reason fields.
5. Label AI suggestions as assistance, not final legal determination.

### P1 — Reliability

1. Remove multi-account trial-credit rotation.
2. Use deterministic backend routing and health checks.
3. Queue offline synchronization with idempotency keys.
4. Add retry/backoff and conflict handling.
5. Cache geocoding and respect provider limits.

---

## 20. Recommended clean target architecture

```text
Android app
├─ local TFLite detector
├─ ML Kit OCR + barcode
├─ deterministic measurement/rules engine
├─ encrypted local audit queue
├─ authenticated Supabase user session
└─ background sync

Cloudflare
├─ static dashboard
├─ API gateway / rate limiting
└─ no permanent secrets in browser assets

Trusted backend or Supabase Edge Functions
├─ signed evidence-upload URLs
├─ server-side validation
├─ audit persistence transaction
├─ PDF generation
└─ optional heavy inference fallback

Supabase
├─ Auth
├─ Postgres with RLS
├─ private evidence bucket
├─ Realtime events
└─ immutable audit/version tables
```

The field scan should remain useful with no network. The network should add persistence, collaboration, and dashboard visibility—not determine whether the inspection can be completed.

---

## 21. Suggested validation checklist before judging

### Repository

- [ ] clean Git status or documented patch set;
- [ ] no secrets in tracked/untracked files;
- [ ] reproducible release build;
- [ ] SBOM/license inventory;
- [ ] exact model checksum recorded.

### Mobile

- [ ] ARM physical-device offline scan;
- [ ] front/back/side/top capture;
- [ ] ₹10 accepted; ₹1/₹2/₹5/₹20 rejected;
- [ ] no-coin manual mode works;
- [ ] missing MRP creates a real failure;
- [ ] no barcode does not pass barcode section;
- [ ] blank weight/price blocked;
- [ ] screen-reader/large-text sanity check;
- [ ] permissions denied/revoked paths tested.

### Data and backend

- [ ] schema migrated without destructive drops;
- [ ] audit survives backend restart;
- [ ] duplicate sync is idempotent;
- [ ] private photo access enforced;
- [ ] audit deletion/modification policy documented;
- [ ] clock/timestamp source documented.

### Dashboard

- [ ] no demo records;
- [ ] no quick bypass in evaluator/production mode;
- [ ] full report and photos load;
- [ ] map fallback is labeled “geocoded,” not GPS;
- [ ] actions do what their buttons claim;
- [ ] mobile browser and slow-network behavior tested.

### Model

- [ ] version v2 trained on real shop sessions;
- [ ] unseen-product benchmark published;
- [ ] per-class precision/recall and confusion matrix;
- [ ] hard-negative benchmark;
- [ ] deterministic same-image test;
- [ ] failure/uncertainty examples included in deck.

### Presentation

- [ ] final 22-page PDF opens on another machine;
- [ ] official format requirements checked;
- [ ] no unreadable small text;
- [ ] legal claims reviewed;
- [ ] live demo warmed and offline fallback rehearsed;
- [ ] backup local video/screenshots available.

---

## 22. Recommended immediate next steps

1. **Rotate every leaked secret before doing anything else.**
2. **Clone/copy the current `farm` repository and preserve a forensic snapshot.**
3. **Run a repository-wide secret scan**, including Git history, APK strings, `.env` files, PowerShell scripts, and generated Worker bundles.
4. **Replace privileged mobile Storage uploads** with authenticated RLS/signed URLs.
5. **Review and migrate the Supabase schema non-destructively.** Do not blindly run a drop-all script against valuable data.
6. **Perform one complete ARM-phone offline acceptance test.** Record screen, logs, timings, and model hashes.
7. **Collect a disciplined real-shop dataset** and retrain v2.
8. **Re-run the benchmark and replace deck metrics** with verified v2 results.
9. **Have statutory rules reviewed** before presenting enforcement/penalty claims.
10. **Open and visually inspect the final 22-page PDF** from the Windows path and archive it with a checksum.

---

## 23. Chronological project timeline reconstructed from the chat

### 3 October 2026 — Recovery and research

- Local repository, backup, APK, model, team form, and official submission template inspected.
- Old VPS and old Supabase confirmed dead.
- Training checkpoint, TFLite models, Colab pipeline, and model report recovered.
- Major discovery: mobile CV/OCR/barcode and many checks were stubs.
- Free infrastructure options researched.
- Temporary VPS deployed and tested.
- 37 Flutter tests passed; real-world model benchmarks run.
- Cloudflare/Modal/HF/Supabase stack assembled.
- ZeroGPU deployment issues diagnosed and fixed.

### 4 October 2026 — Product rewrite and polish

- UI motion system, animated auth, and drawer implemented.
- Real TFLite/ML Kit/barcode paths added.
- Failure and manual-measurement flows built.
- Hardcoded audit passes removed.
- Consumer Scan & Verify built.
- Supabase photo uploads and dashboard dossier/map added.
- Report submission timeout, map navigation, hash, and engine bugs fixed.
- On-device-first/fallback architecture introduced.
- SIH26034 public branding removed.
- Dashboard login and JavaScript failures repaired.
- Demo data removed.

### 5 October 2026 — Dashboard refinement and SEVA deck

- End-to-end scan with photos and zero demo data verified.
- Retailer-address propagation fixed.
- Dashboard cards made compact and premium.
- Central and dossier maps fixed with geocoding fallback.
- Winning SIH decks researched.
- All 22 SEVA pages rendered as images and assembled into the final PDF.
- Multiple QA passes fixed layout and content density.
- Final PDF copied to Downloads and verified as 22 pages.

---

## 24. Final state in one sentence

A visually polished, substantially more honest SEVA prototype was recovered and upgraded into a functioning app–dashboard–evidence pipeline with a completed 22-page submission PDF, but it still requires credential rotation, safe Supabase persistence, physical ARM/offline validation, model retraining, and legal review before it should be treated as secure, durable, or field-ready.

---

## Appendix A — Public/non-secret endpoints and identifiers mentioned

```text
Dashboard:
https://legalmetrology-control-room.renu8059r.workers.dev

HF ZeroGPU demo:
https://crazylemonade-legal-mythology.hf.space

Historical Modal endpoint:
https://renu8059r--legalmetrology-backend-api.modal.run

Temporary VPS used during testing:
139.84.166.142

Dead historical VPS:
139.84.147.19

Android package:
gov.in.legalmetrology.auditor
```

These endpoints may no longer be available and should not be considered guaranteed.

---

## Appendix B — Sensitive material intentionally omitted

The source contains:

- API tokens and token secrets;
- Supabase privileged key;
- VPS password;
- demo login passwords;
- personal phone/address/email/DOB data;
- Base64 attachment payloads.

They were not copied into this Markdown file. Rotate/revoke them at their providers.

---

## Appendix C — Source

Original project-chat JSON supplied by the user:

```text
https://huggingface.co/buckets/crazylemonade/storage/resolve/seva-2026-project-research-report.json?download=true
```

Local downloaded copy used for this reconstruction:

```text
/home/user/seva-2026-project-research-report.json
```

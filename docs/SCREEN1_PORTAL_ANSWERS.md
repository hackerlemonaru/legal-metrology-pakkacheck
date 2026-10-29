# SEVA FIRST 2026 — Screen-1 Portal Answers (copy-paste ready)
**Team Outliers · Packaging Auditor** — paste each block into the matching portal field.

---

## 1. Problem Statement in Simple Language *(Required)*

> Every packaged product sold in India must legally declare its MRP, net quantity, manufacturer details, dates and consumer-care contact at letter sizes fixed by the Legal Metrology (Packaged Commodities) Rules, 2011. In reality these declarations are scattered across the front, back, side and top of small, curved, shiny packs. A field inspector today checks them with a ruler and bare eyes, records findings by hand, and struggles to produce tamper-proof evidence — so inspections are slow, inconsistent and easy to dispute, while consumers keep being charged above the printed MRP. We built a smartphone assistant that photographs a pack, uses an ordinary ₹10 coin as a 27.00 mm physical size reference, reads and measures every declaration automatically, applies the statutory rules transparently, and seals the result into a hash-locked audit dossier on a live control-room dashboard. The officer always remains the final decision-maker.

## 2. Where the Problem Was Observed *(Required)*

> Delhi–Faridabad retail corridor: kirana stores and supermarkets in Faridabad (Sector 15 Market, Ballabgarh) and Delhi (Lajpat Nagar, Paharganj), while running complete audits on everyday packs such as 1 kg iodised salt. We repeatedly observed declarations split across multiple pack faces, glare and curvature making letter heights impossible to judge by eye, side/top MRP printing that a two-face check misses, and retail selling prices above the printed MRP (a direct Rule 18(2) violation). Prototype field runs exposed the same workflow failures officers face daily: a missing barcode slipping through, and cloud-dependent scans dying on weak connectivity — which drove our offline-first, multi-face, failure-aware design.

## 3. Photographs / Video / Evidence of Problem *(Optional — fill it, it scores)*

**Evidence Summary / Description:**

> Working-prototype evidence: (1) live control-room dashboard with real field audits AUD-2026-415044 and AUD-2026-536989 — ₹10 coin calibration at 0.13968 mm/px, 16-section statutory verdicts, SHA-256-sealed evidence chain, GPS-pinned compliance map; (2) inspector mobile app with task/raid workflow; (3) model validation — YOLOv8 detector at mAP@50 0.801, 183/183 correct ₹10 coin detections in controlled close-up testing; (4) internal test records: 37/37 Flutter suite, 23/23 backend acceptance, 15/15 edge acceptance, 160 stress requests with 0 failures. Screenshots and test data are in the attached supporting archive; the dashboard and AI demo are live at the links provided.

**Evidence Drive / Cloud Links** (single line):

```
https://legalmetrology-control-room.renu8059r.workers.dev | https://crazylemonade-legal-mythology.hf.space
```

## 4. Who is Affected & Approximate Number Affected

**Short field (number):**
```
140+ crore consumers of packaged goods; thousands of Legal Metrology field officers nationwide
```

**Target beneficiary group:**
```
Legal Metrology enforcement officers (primary users); consumers in every Indian household buying packaged commodities; compliant manufacturers seeking fair competition
```

## 5. Evidence of User / Problem Interaction

> The prototype has been shaped by continuous hands-on inspection runs with real retail packs — a build-with-users loop of Observe → Adapt → Verify. Field runs exposed concrete pain points: a two-face capture flow missed side/top MRP declarations; no-coin situations created dead ends; incomplete entries could reach report stage. Each finding shipped as a fix: side/top capture, manual steel-ruler entry mode, mandatory measured weight and selling price, explicit "MRP not printed" violation flow, and hash-sealed photos. We then re-ran complete audits — AUD-2026-415044 closed 16/16 sections with a sealed evidence chain on the live dashboard. Structured interviews with Legal Metrology personnel and shopkeepers are scheduled for Days 1–10 and Days 53–63 of the 75-day plan to extend this loop.

## 6. Existing Situation / Solutions & Identified Gaps *(Required)*

> Current approaches each solve only a slice: (1) Manual checklist + ruler — legally familiar but slow, subjective on curved/glossy packs, and produces disputable paper evidence. (2) Barcode/consumer apps (e.g. Smart Consumer) — identify the product but never verify printed declaration sizes or statutory completeness. (3) Generic OCR apps — read text but cannot establish physical scale (is that MRP 1 mm or 3 mm tall?), legal thresholds, or chain of custody. (4) Cloud-only AI tools — fail on field connectivity, latency and cost. (5) Standalone dashboards — visualise records but are disconnected from capture, hashes and source photos. The unfilled gap: an officer-controlled, offline-first workflow that combines physical calibration, multi-face declaration search, transparent rule-by-rule legal reasoning and tamper-evident reporting in one chain.

## 7. Proposed Solution & What is New About the Idea *(Required)*

> Packaging Auditor = Android app + secure control room. On the phone itself (no network needed): TFLite object detection, Latin + Devanagari OCR and EAN-13/GTIN scanning. A ₹10 bimetallic coin placed beside the pack gives an exact 27.00 mm reference, converting pixels to millimetres so declaration letter heights are measured, not guessed. The engine evaluates a 16-section statutory audit against Rules 6, 7, 9 and 18(2), stores observed vs required value with a plain-language explanation for every check, applies a ±0.30 mm borderline band that routes close calls to officer review instead of forcing a verdict, and hash-seals photos + GPS into a dossier synced to a live dashboard with a compliance map. What is new: the enforcement-grade combination — ₹10-coin-only calibration, multi-face declaration search, boundary-honest verdicts, citation-level legal transparency and offline-to-control-room evidence continuity — which our patent-landscape screening shows is unclaimed.

## 8. Sketch / Diagram / Conceptual Model *(Optional — fill it)*

**Architecture / Mechanism Description:**

> Three-lane architecture. Lane 1 — Field device: camera/gallery → on-device TFLite detector + OCR + barcode → ₹10 calibration + statutory rule engine → encrypted offline queue; a complete inspection works with zero connectivity. Lane 2 — Trusted edge/API: authentication, signed evidence upload, server-side validation, optional heavy-inference fallback. Lane 3 — Data & control room: audit store, hash-sealed private evidence, realtime dashboard with KPIs, triage, GPS compliance heatmap and repeat-offender intelligence. Network adds persistence and supervision — it never decides whether a scan can complete. Full diagram on the link and inside the uploaded deck.

**Diagram / CAD / Sketch URL Link:**
```
https://legalmetrology-control-room.renu8059r.workers.dev/CONCEPTUAL_ARCHITECTURE.png
```

## 9. Approximate Cost & Expected Benefit *(Required)*

**Estimated Prototype Cost field:**
```
₹20,700 total for the full 75-day plan (software-first: ₹500 reference coins/rulers, ₹6,000 field travel, ₹1,500 printing/consent, ₹3,000 capped cloud, ₹4,000 data/annotation, ₹3,000 demo kit, ₹2,700 contingency). No hardware BOM — runs on existing Android phones.
```

**Expected tangible benefits field:**
```
One-visit, court-ready audits: 16 statutory checks measured and sealed in minutes instead of multi-step manual measurement; every verdict carries observed vs required values with rule citations, cutting disputes; consumers protected from above-MRP overcharging (Rule 18/2); supervisors get live statewide visibility and repeat-offender intelligence at near-zero recurring cost (on-device AI, free-tier infrastructure).
```

## 10. 75-Day Work Plan & Milestone Schedule *(Required)*

> Days 1–10: stakeholder & problem validation with Legal Metrology personnel, consent protocol, law matrix freeze, security baseline — M1: validated requirements + interview log. Days 11–25: real-shop image collection across front/back/side/top faces with hard negatives and leakage-safe split — M2: frozen dataset manifest. Days 26–40: retrain & evaluate detector v2, threshold calibration, on-phone ARM offline benchmark — M3: offline v2 release candidate. Days 41–52: durable database migration, row-level security, signed evidence uploads, retry/idempotency, accessibility — M4: restart-safe system. Days 53–63: multi-shop pilot in relevant environment + usability sessions, capturing errors, latency and corrective-action feedback — M5: pilot evidence pack. Days 64–70: priority defect fixes, legal/domain review, reliability & security testing. Days 71–75: final dataset/test summary, impact analysis, demo rehearsal, submission package — M6: handover.

## 11. Team Composition & Member Roles *(Required)*

> Rahul Kumar — Team Lead & Stakeholder Validation: programme coordination, ethics/consent, stakeholder access, milestone sign-off. Aryan Singh — Mobile & Systems: Flutter capture flow, offline queue, APIs, integration, Android release builds. Himanshi Jakhar — AI & Data: data protocol, annotation QA, model training/evaluation, model card, failure analysis. Ajay Tewatia — Compliance & QA: statutory rule matrix, test cases, audit language, legal references, documentation. Vishwanath Sharma — Dashboard & Deployment: control-room UI, compliance map, evidence experience, deployment monitoring, demo runbook. All five members are hands-on builders; the working prototype, trained model and live dashboard were produced entirely by the team.

## 12. Resource / Facility Requirements & Entry TRL

**TRL dropdown:** select **TRL 4 — Technology Validated in Lab** (working app, trained model at mAP@50 0.801, 75+ automated tests green, live dashboard, complete end-to-end audit dossiers). If the dropdown lists only lower options, pick the highest available and state TRL 4 in the text box.

**Facilities text:**
```
Institution CSE lab access for testing sessions; team-owned laptops and Android devices; ₹10 reference coins, steel rulers and phone stand; consented access to retail packs in partner shops; free-tier GPU (Colab) for retraining; secure free-tier cloud services for dashboard and evidence storage; review sessions with Legal Metrology officials to be arranged during the pilot window.
```

---

# Upload checklist

| Portal slot | File | Size | Limit |
|---|---|---|---|
| **PPT (Mandatory)** | `SEVA_FIRST_2026_Team_Outliers_Stage1.pptx` | 4.8 MB | 20 MB ✅ |
| **Optional Supporting Evidence** | `SEVA_OPTIONAL_SUPPORTING_EVIDENCE.zip` (refreshed today — new dashboard screenshots inside) | 1.4 MB | 20 MB ✅ |

Never upload `team-outliers-registration.pdf` anywhere (contains personal data; the portal already has your registration).

# Optional additions that would look great (ranked)

1. **2–3 minute demo video** — the single biggest shortlist booster according to past national-hackathon winners. Phone screen-record: open app → place ₹10 coin → scan pack → verdict appears → open dashboard → dossier + map pin. Upload unlisted to YouTube, paste the link alongside the two links in Point 3. Say the word and I'll write you a timed shot-by-shot script.
2. **Already done for you today:** evidence ZIP refreshed with the new populated-dashboard screenshots; architecture diagram now at a live public URL for Point 8; live dashboard + AI demo links for Point 3.
3. **Google Drive mirror** (5 min, optional): upload the same 4 evidence PNGs + architecture PNG to a public Drive folder and add that link in Point 3 — some jurors trust drive.google.com links more than unfamiliar domains.
4. **During evaluation:** keep the control room open in a tab — a live login beats any screenshot if jurors ask "does it actually work?"

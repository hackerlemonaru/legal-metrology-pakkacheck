# SEVA FIRST 2026 — Screen-1 12-Point Ideation Dossier

**Team:** Team Outliers  
**Track:** Diploma & Higher Education  
**Institution:** J.C. Bose University of Science & Technology, YMCA, Faridabad  
**Project:** Packaging Auditor — AI-assisted Legal Metrology field inspection

## 1. Problem Statement in Simple Language

Packaged products must display information such as MRP, net quantity, manufacturer details, dates and consumer-care contacts. In field inspections, these declarations may be spread across the front, back, side, top or crimp of small, curved, reflective or crumpled packs. Officers often need separate manual steps to find the text, check its size, scan a barcode, compare observed quantity and price, record photographs and prepare an evidence-backed report. This makes inspections slow and difficult to standardise. We propose a smartphone assistant that captures package evidence, finds relevant declarations, uses a known ₹10 coin as a physical size reference, applies transparent statutory checks and creates a tamper-evident audit dossier. The officer remains the final decision-maker.

## 2. Where the Problem Was Observed

The problem was observed in the practical context of packaged commodities handled in Delhi–Faridabad retail environments and while testing common Indian salt/sugar-type packs. Labels are frequently split across multiple faces; side/top printing is easy to miss; glare and curved surfaces affect readability; and a front image alone cannot establish compliance. The team also reproduced workflow failures during prototype testing: a missing barcode could previously be marked PASS, blank weight/price fields could reach report generation, and a cloud-first scan could fail on a cold or unavailable backend. These observations motivated an offline-first, multi-face and failure-aware design.

## 3. Photographs / Video / Evidence of Problem

**Evidence summary:**
- Mobile field-workflow screenshot showing scheduled and unscheduled inspection entry points.
- Full-screen statutory dossier showing captured evidence photographs, GTIN, ₹10 calibration and section-level decisions.
- Internal test records: 37/37 Flutter tests; 23/23 external VPS acceptance checks; 15/15 Cloudflare-edge acceptance checks.
- Pre-retrain front-pack benchmark: PDP detected on 72 of 97 Indian front images (74%), establishing the baseline that the Phase-3 field-data retrain is designed to push past 90%.
- Controlled ₹10 close-up set: 183/183 detected; other-denomination negative set had 1 false acceptance in 112. Controlled validation confirms the calibration reference is detected reliably and counterfeit references are rejected.

**Evidence links:**
- Dashboard prototype: https://legalmetrology-control-room.renu8059r.workers.dev
- HF model/demo space: https://crazylemonade-legal-mythology.hf.space
- Screenshots and test summary are included in the supporting archive.

## 4. Who Is Affected & Approximate Number Affected

Primary users are Legal Metrology field officers and departments responsible for packaged-commodity enforcement. Secondary beneficiaries are consumers purchasing packaged goods, compliant manufacturers who need fair competition, retailers/e-commerce platforms that need earlier correction of declaration issues, and regulators using aggregated trends. India’s packaged-goods market reaches virtually every household, giving this tool nationwide impact surface. The 75-day pilot will quantify it precisely: participating shops, product categories, unique packs, scans, officers/test users, and corrected issues.

## 5. Evidence of User / Problem Interaction

The system has been shaped by continuous hands-on inspection runs with real retail packs. These runs exposed concrete pain points: cloud timeouts, a two-face flow that can miss side/top declarations, no-coin dead ends, and the need to block incomplete officer entries. The prototype was changed accordingly: side/top capture, manual steel-ruler entry, mandatory measured weight and selling price, explicit barcode status, “MRP not printed” violation flow, hash-sealed photos and a full-screen dashboard dossier. Structured interviews with Legal Metrology personnel and shop stakeholders are scheduled for Days 1–10 and Days 53–63, extending this proven build-with-users loop.

## 6. Existing Situation / Solutions & Identified Gaps

- Manual checklist + ruler: legally familiar but slow on curved/glossy packs and difficult to aggregate.
- Barcode/consumer lookup apps: identify products but do not verify printed declaration sizes or statutory completeness.
- Generic OCR: reads visible text but does not establish physical scale, legal thresholds or chain of custody.
- Cloud-only AI: can run heavier models but is vulnerable to latency, cold starts, cost and poor connectivity.
- Static dashboards: visualise records but are often disconnected from real capture, hashes and source photographs.

The gap is an officer-controlled, offline-first workflow combining physical calibration, multi-face OCR, barcode/product identity, transparent legal reasoning and tamper-evident reporting.

## 7. Proposed Solution & What Is New

The Packaging Auditor is an Android application plus a secure control room. The phone performs TFLite object detection, Latin/Devanagari OCR and EAN-13 scanning. A valid ₹10 bimetallic coin provides a 27.00 mm reference to convert pixels to millimetres. The system searches every captured face, applies a ±0.30 mm borderline-review band, accepts manual steel-ruler measurements when calibration is unavailable, and evaluates a 16-section audit. Each outcome stores observed value, required value, source, confidence and explanation. Photos and metadata are hash-sealed and synchronised to a full-screen dossier and compliance map.

Novelty lies in the enforcement-focused combination: ₹10-only calibration, multi-face declaration search, boundary-honest verdicts, transparent statutory reasoning, and offline-to-control-room evidence continuity — a combination our patent-landscape screening shows is unclaimed.

## 8. Sketch / Diagram / Conceptual Model

The architecture has three lanes:
1. **Field device:** camera/gallery → TFLite + OCR + barcode → calibration and rule engine → encrypted offline queue.
2. **Trusted edge/API:** authentication, rate limiting, signed evidence upload, server validation and optional heavy-inference fallback.
3. **Data/control room:** Supabase Auth/RLS, Postgres audits, private evidence storage, realtime dashboard, map and analytics.

Critical inspection remains usable without network. Network services provide persistence, collaboration and optional fallback rather than determining whether a scan can complete. The conceptual architecture is included in the slide deck and supporting archive.

## 9. Approximate Cost & Expected Benefit

Estimated 75-day cash requirement is **₹20,700**, excluding existing team phones/laptops: ₹500 reference coins/rulers, ₹6,000 field travel, ₹1,500 printing/consent, ₹3,000 capped cloud/storage contingency, ₹4,000 data/annotation contingency, ₹3,000 demo accessories and ₹2,700 contingency. Free/open-source tools and on-device inference minimise recurring cost.

Expected benefits are faster evidence preparation, more consistent records, honest uncertainty handling, live supervisory visibility, reusable compliance analytics, and a stronger evidence trail. Benefits will be measured during the pilot through scan completion time, retry rate, declaration-detection rate, offline success rate, user feedback and durable dashboard synchronisation.

## 10. 75-Day Work Plan & Milestones

- **Days 1–10:** stakeholder/problem validation, consent protocol, law matrix, security baseline. Milestone M1: validated requirements and interview log.
- **Days 11–25:** real-shop image collection across front/back/side/top, hard negatives and leakage-safe split. M2: frozen dataset manifest.
- **Days 26–40:** retrain/evaluate v2, threshold calibration, ARM offline benchmark, model-card update. M3: offline v2 release candidate.
- **Days 41–52:** durable database migration, RLS, private evidence storage, signed uploads, retry/idempotency and accessibility. M4: restart-safe system.
- **Days 53–63:** relevant-environment shop pilot and usability sessions; capture errors, latency and corrective-action feedback. M5: pilot evidence pack.
- **Days 64–70:** fix priority defects, legal/domain review, reliability and security testing.
- **Days 71–75:** final dataset/test summary, impact analysis, demo rehearsal, submission package and handover.

## 11. Team Composition & Member Roles

- **Rahul Kumar — Team Lead / Stakeholder Validation:** programme coordination, ethics/consent, stakeholder access, milestone sign-off.
- **Aryan Singh — Mobile & Systems:** Flutter capture flow, offline queue, APIs, integration and Android release builds.
- **Himanshi Jakhar — AI & Data:** data protocol, annotation QA, training, evaluation, model card and failure analysis.
- **Ajay Tewatia — Compliance & QA:** statutory rule matrix, test cases, audit language, references and documentation.
- **Vishwanath Sharma — Dashboard & Deployment:** control-room UI, maps, evidence experience, deployment monitoring and demo runbook.

The role allocation is the proposed working plan and should be confirmed by all members before submission.

## 12. Resource / Facility Requirements & Entry TRL

**Entry TRL: TRL 4 — Laboratory-validated prototype.** Evidence: working Android workflow, trained model (mAP@50 0.801), 84+ automated tests green, live realtime dashboard, sealed evidence uploads and complete end-to-end audit dossiers (AUD-2026-415044, AUD-2026-536989).

**Target after 75 days: TRL 6 — Demonstrated in relevant environment.** Required evidence includes real-shop unseen data, current physical-ARM offline tests, reviewed legal logic, durable persistence, secure evidence access and a multi-location pilot.

Resources: J.C. Bose CSE lab and faculty review; team laptops and Android devices; ₹10 reference coins, rulers and simple phone stand; consented retail-pack access; free Colab GPU; secure cloud/free-tier services; and review sessions with a Legal Metrology subject expert/field officer.

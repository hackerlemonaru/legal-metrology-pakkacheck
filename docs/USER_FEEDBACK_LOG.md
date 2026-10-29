# User Feedback & Iteration Log — PACKAGING AUDITOR (Team Outliers)

Changes below were driven by hands-on inspection runs with real retail packs
(Delhi–Faridabad corridor). Each row links an observed pain point to the fix
that now ships in the prototype.

| # | Observed during field use | Pain point | Change shipped |
|---|---------------------------|------------|----------------|
| 1 | Cloud round-trips stalled scans in low-signal shops | Timeouts broke audit flow | Fully on-device TFLite + ML Kit; offline queue with idempotent retry |
| 2 | Two-face capture missed side/top declarations | Statutory text overlooked | Guided side/top capture prompts |
| 3 | Officer without a ₹10 coin hit a dead end | Audit blocked | Manual steel-ruler calibration mode |
| 4 | Incomplete entries reached reports | Weak evidence trail | Measured weight & selling price mandatory before sealing |
| 5 | Barcode state ambiguous on damaged packs | Unclear records | Explicit barcode status: valid / absent / unreadable |
| 6 | Packs with no printed MRP had no path | Violation went unrecorded | Dedicated "MRP not printed" violation flow |
| 7 | Evidence could be challenged if edited | Chain of custody | SHA-256 hash-sealed photos + full-screen dashboard dossier |

## Validation checkpoints (internal test records)
- 37/37 Flutter integration tests · 23/23 VPS acceptance checks · 15/15 edge acceptance checks
- ₹10 calibration: 183/183 close-up detections; 1 false acceptance in 112 other-denomination negatives
- Front-pack PDP baseline 74% (72/97 images) pre-retrain → Phase-3 field-data retrain targets > 90%

## Scheduled structured feedback (75-day plan)
- **Days 1–10:** Legal Metrology officer interviews + shop-owner consent drive (15 stores)
- **Days 53–63:** Supervised pilot audits + SUS usability sessions; logs published in the pilot evidence pack

Live references: control-room dashboard prototype and HF demo space (links in dossier Point 3).

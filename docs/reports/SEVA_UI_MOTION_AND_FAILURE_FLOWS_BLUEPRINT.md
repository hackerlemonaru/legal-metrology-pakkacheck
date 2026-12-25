# UI MOTION & FAILURE-FLOW REDESIGN BLUEPRINT — "Apple-level smooth" for the Legal Metrology Auditor
**Date:** 04 Oct 2026 · **Mode:** design/research (no code changed) · Verified on-device: failure flows tested live on the emulator.

---

## 1. WHAT THE FAILURE TESTS PROVED (your "always passes" suspicion — CONFIRMED)
| Test on device | Result | Root cause |
|---|---|---|
| Hidden-MRP sugar packet as Photo 1 (salt task) | Bounced: "NO USABLE PACKAGE EVIDENCE DETECTED" | `inspection_page.dart:99` rejects when `detectedObjects.isEmpty`; backend returns `dets=[]` for that photo → **the app has NO path to declare an MRP violation** |
| Real packet with NO coin | Bounced: "REFERENCE COIN NOT VALIDATED" | Correct rejection, but a **dead-end**: no "continue without coin" or "mark violation" option |
| Nutrition-table hidden | Cannot even be tested | Nutrition detection is a backend fixture; no UI surface for it |
| Normal scan (salt back+front) | Passes 19/0 | Backend MRP/NetQty measurements are FIXED pixel fixtures × photo scale — the only real FAIL path is the sugar-name demo rule |

**Conclusion:** the app cannot fail in the field — which means it cannot be trusted as an enforcement tool. Phase-1 must add REAL detection (ML Kit OCR anchoring) + the violation-declaration flows below.

## 2. THE "MRP NOT DETECTED" FLOW (your exact ask, designed)
Trigger: after Photo 2 (front) processing, the anchor-regex finds no MRP on any captured face → a **Material 3 modal bottom-sheet** slides up (never a blocking red screen):

```
┌──────────────────────────────────────────────┐
│  ⚠  MRP declaration not detected             │
│  No MRP text was found on the captured      │
│  faces of this package.                     │
│                                              │
│  [📷  RETAKE FRONT PHOTO]                    │
│                                              │
│  [📏  IT'S PRINTED ON THE SIDE →             │
│        CAPTURE SIDE / TOP FACE]              │
│  (small packs often print MRP on sides;      │
│   large packs sometimes hide it)             │
│                                              │
│  [🚫  MARK AS NOT PRINTED → VIOLATION]       │
│  Records Rule 6(1)(e) breach + ₹15k–25k      │
│  indicative compounding (Sec 36)             │
└──────────────────────────────────────────────┘
```
- Same sheet pattern for: **coin not detected** (retake / hold-coin-flat guidance / continue-without-calibration → manual mm entry) and **nutrition table not found** (retake / capture back face / mark not present).
- Each "MARK AS..." action creates a statutory check result with the officer's attestation + the exact faces checked (chain-of-custody: each face already carries SHA-256). The audit report then reads: "MRP NOT FOUND on 4 captured faces (front, back, left, right) — Rule 6(1)(e) FAIL" — turns hidden-MRP from a UX bug into the app's best enforcement story.

## 3. MEASURING SIDE-PRINTED MRP WITHOUT A SIDEWAYS COIN (the physics problem, solved)
The ₹10 coin can't rest on a vertical side panel. Three-layer solution (₹10 stays the ONLY calibration standard, per AGENTS.md):

1. **PRIMARY — Self-referential scale transfer (the pack becomes the ruler):**
   - Calibrate ONCE with the coin on any horizontal face (front lying flat, or the top face) → px/mm known → the pack's own edge (e.g., pack width) is now known in mm.
   - Capture the side face straight-on (existing 15° tilt gate enforces near-orthogonal) → YOLO pdp box gives the shared vertical edge in px → `px/mm(side) = known_mm(edge) / edge_px` → measure the side text with coin-anchored mm. No new fixture; mathematically traceable to the ₹10.
2. **SECONDARY — Hold-the-coin-against-the-side:** guidance overlay ("press the ₹10 flat against the side panel, camera straight-on") + the same ellipse validation; works when the pack can't lie flat (tall rigid packs, tins).
3. **FALLBACK — Officer steel-ruler entry:** app shows "CALIBRATED MEASUREMENT UNAVAILABLE" → officer photographs a steel ruler against the side + types the measured mm → recorded as **"MANUAL ENTRY (Officer-verified, ruler photo attached)"**. Legally bulletproof (officer testimony + evidence photo), honest per the no-fake-claims rule.

## 4. APPLE-LEVEL MOTION BLUEPRINT (research: official `animations` package v3.0.0 + Apple HIG motion)
**Quick win found in our own logcat:** the app currently **opts OUT of Flutter's Impeller renderer** (deprecation warning at every boot). Removing the opt-out = modern GPU pipeline, smoother curves, better anti-aliasing — one-line fix.

**Transition grammar (use the official `animations` package patterns):**
| Where | Pattern | Feel |
|---|---|---|
| Task card → Inspection page | **Container transform** (card morphs into the page) | Apple "card expands" hero moment |
| Photo 1 → Photo 2 → Review → Report | **Shared axis X** (forward/back slides + fade) | Spatial flow, user always knows where they are |
| Login → Home | **Fade through** | Clean identity switch |
| Sheets/dialogs (MRP-not-detected) | **Fade + slide-up 300ms, spring settle** | iOS sheet physics (`Curves.easeOutCubic`, ~350ms) |
| Lists (tasks, rules, audit sections) | **Staggered entrance** (35–50ms offsets, slide+fade) | Polished, not flashy |
| Live scan overlay | Scan-line pulse + confetti-free tick on detection, haptic `lightImpact` | Judge sees the AI "lock on" |

**Micro-interactions:** buttons scale to 0.97 on press (100ms) + haptic; PASS verdict = animated checkmark pop + mm gauge draw-in; FAIL = crimson banner shake + compounding band reveal; stats = count-up (`TweenAnimationBuilder`); skeletons shimmer while scanning (replaces the current static "PROCESSING" text).
**Rules:** durations 250–400ms; never block UI on network (already true); 60fps via Impeller; respect reduced-motion accessibility setting.

## 5. SIDE DRAWER (replacing the white 3-dot dropdown)
- `Scaffold.endDrawer` with custom styling: slides from the right with the native spring, **navy scrim + blur** (BackdropFilter) behind it.
- Drawer surface: white/ivory `#F8FAFC`, top = inspector profile card (navy `#0F2B5B`, gold `#B45309` accent underline, role chip, district).
- Sections with Material icons: MY AUDITS · DRAFTS · LAW CONFIG · IMAGE MODE · SETTINGS · ABOUT — each with active-state highlight and 0.98-press-scale.
- 3-dot button morphs into the drawer trigger (rotation 90° on open).
- Motion: drawer 300ms ease-out; scrim fades 250ms; content items stagger in 40ms apart.

## 6. RULES / LAW-CONFIG REDESIGN (from "lists of rule" to a statutory library)
- **Rule-family cards** (Rule 6 Declarations · Rule 7 Heights · Rule 8 Placement · Rule 9 Language · Rule 11/First Schedule MPE · Rule 18 Price · Sec 36 Compounding) — each card: icon, one-line purpose, count of checks, severity color bar.
- **Expandable tables** (ExpansionTile): alternating row tint, fixed numeric columns right-aligned mono font; MPE bands rendered as mini bar-visuals; search + filter chips (by section / severity / mandatory-vs-conditional).
- In the **audit report**: each of the 16 sections becomes a status card — status color chip, "why" explanation sentence, citation footer, expandable measurement detail; violations pinned to top with crimson accent + Section 36 band badge.

## 7. IMPLEMENTATION ORDER (when we start Phase-1.5 "Polish Sprint", ~3–4 days)
1. Remove Impeller opt-out + swap page transitions to `animations` patterns + staggered lists (biggest smoothness jump, lowest risk)
2. Side drawer + menu restyle
3. MRP/coin/nutrition bottom-sheet declaration flows + backend real-OCR anchoring (kills the always-passes problem)
4. Side-face capture step + self-referential scale transfer + manual-entry fallback
5. Law-config card library + audit report cards
6. Micro-interactions pass (haptics, count-ups, skeletons, verdict animations)

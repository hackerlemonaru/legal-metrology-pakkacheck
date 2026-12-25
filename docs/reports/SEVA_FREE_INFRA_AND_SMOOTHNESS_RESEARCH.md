# FREE-INFRA + SMOOTH-DEMO DISCOVERY REPORT — Legal Metrology Auditor for SEVA FIRST 2026
**Date:** 03 Oct 2026 · **Mode:** research/discovery only — nothing coded, nothing deployed.
**Verified live from:** HF docs, Cloudflare docs, Supabase pricing, Render docs, Koyeb/Modal/Val Town pricing, pub.dev package pages, DDG (keep-alive patterns).

---

## PART 1 — THE FREE HOSTING LANDSCAPE (verified October 2026)

### 1.1 What's dead or unusable (confirms your suspicion)
| Service | Verdict | Detail |
|---|---|---|
| Oracle Always Free VPS | ❌ skip | Still "offered", but in practice capacity walls + card verification make it unavailable (your experience confirmed) |
| Google Cloud free VM | ❌ skip | Same story — billing account + region capacity |
| **Koyeb free tier** | ❌ **DEAD** | Now Pro $29/mo (Koyeb joined Mistral AI) |
| Glitch hosting | ❌ dead | App hosting ended July 2025 |
| Fly.io free | ❌ gone | No meaningful free allowance anymore |
| Replit hosting | ❌ skip | Free hosting effectively removed |
| HF Docker Space | ⚠️ paid | Creating Docker Spaces now requires PRO ($9/mo) |
| HF Gradio (CPU basic) | ⚠️ paid | Same PRO requirement — **EXCEPT** the 2 free ZeroGPU slots below |

### 1.2 What is genuinely FREE and usable (all verified today)
| Service | Free tier (verified) | What it gives us | Sleep behavior |
|---|---|---|---|
| **Modal Starter** | **$0 + $30/month compute credits**, no monthly fee; scale-to-zero with **1–2 s container spin-up**; 5 cron jobs; custom images; 1 TiB egress | **The FastAPI backend** (OpenCV + ai-edge-litert run natively). An always-on 0.125-core/128 MiB container costs ~$4–5/mo → fits INSIDE the free credit. Or scale-to-zero + pinger | Never sleeps if we keep it warm; cold start only 1–2 s even if it does |
| **Hugging Face ZeroGPU** | **2 free Gradio Spaces** (account 30+ days old, good standing); Gradio SDK only; 5 min/day free GPU quota (our YOLO runs on CPU in ~70 ms anyway — GPU not needed); RTX Pro 6000-class hardware | **Public "try the model" demo + model card + dataset** — huge judge credibility ("our model is open on Hugging Face") | Sleeps after ~48 h inactivity → pinger |
| **HF Static Space** | Free forever | Alternative home for the dashboard (or CF Pages — see below) | Never sleeps |
| **Cloudflare Workers + Pages** | Pages/Workers-static-assets: free, **never sleeps**; Workers: 100k req/day, **5 cron triggers/account** (10 ms CPU each — fine for pinger/proxy), no card | **Dashboard hosting + the cron pinger + optional API proxy** (hide keys, COOP/COEP, URL stability) | Never sleeps |
| **Supabase Free** | 50k MAU, unlimited API, 500 MB DB, 1 GB files, **Realtime: 200 concurrent / 2M msgs/mo**, Edge Functions 500k invocations, 2 projects | **Auth + DB + LIVE dashboard feed (replaces the dead VPS WebSocket entirely)** | ⚠️ **Pauses after 1 week of inactivity** → weekly ping fixes |
| **Val Town Free** | **15-min cron intervals**, 100k runs/day, 1 min/run, no card | **Independent keep-alive pinger #2** | N/A (serverless) |
| **GitHub Actions** | Free on public repos, cron down to 5-min (timing drifts ±) | Pinger #3 + HF-restart-via-API resurrection job | N/A |
| **UptimeRobot / cron-job.org** | 50 monitors @ 5-min, free; email alerts | Pinger #4 + **alerting** if anything dies | N/A |
| **Google Colab** | Free T4-class GPU sessions | Model retraining (this is how v1 was trained) | Session limits only |
| **Your test VPS** | Unguaranteed | **Dev/test box ONLY** — never a runtime dependency | Assume it dies anytime — by design nothing demo-critical lives there |

### 1.3 Keep-alive / "free bot hosting to ping the Space" — the exact answer
Self-ping from inside a Space is impossible (it's asleep). External free pingers, in recommended redundancy:

1. **Cloudflare Worker + Cron Trigger** (primary): one Worker, `scheduled()` handler, cron `*/10 * * * *` → `fetch(spaceUrl)` + `fetch(supabaseRestUrl)` + `fetch(modalHealthUrl)`. Uses 144 runs/day of your 100k. Free plan allows **5 cron triggers per account** — enough for pings + a weekly Supabase anti-pause + a pre-demo warm-up.
2. **Val Town cron** (backup): 15-min interval, 100k runs/day free — survives even if Cloudflare account has issues.
3. **UptimeRobot** (monitor + alert): 5-min pings + email alert if a Space/endpoint goes red.
4. **GitHub Actions** (resurrection): the community-standard pattern (`hf_restart_cron` style) uses `huggingface_hub` to **restart a slept Space via API** even if pings fail.
5. **Demo-day ritual**: manually hit all URLs once **15 min before** any demo/rehearsal (cold wake of a slept HF Space can take ~1–2 min; Modal wakes in 1–2 s; Supabase unpauses on first request).

HF's own docs/community confirm free Spaces sleep after **~48 h of inactivity** and external keep-alive pings are the standard, widely-used pattern (multiple maintained GitHub repos do exactly this).

### 1.4 The ₹0 architecture (demo fully functional, VPS-independent)
```
ANDROID APK — 100% self-sufficient at scan time (NO server needed):
  tflite_flutter  → yolov8n.tflite real on-device inference (XNNPACK, isolate)
  ML Kit OCR v2   → real text blocks/lines/elements with real bounding boxes
  mobile_scanner  → real EAN-13 decode (ML Kit, autoZoom)
  Dart engine     → coin geometry + anchored mm measurement + borderline hysteresis
        │ background sync (offline queue, never blocks UI)
        ▼
  SUPABASE FREE — auth + Postgres + REALTIME channel
        │ (postgres_changes → live dashboard feed; kills the old VPS WebSocket)
        ▼
  DASHBOARD on CLOUDFLARE PAGES — free, global CDN, never sleeps
        │
  OPTIONAL (free): MODAL STARTER — Gemini "verify" endpoint / PDF dossier / heavy re-analysis
  OPTIONAL (free): HF ZEROGPU GRADIO SPACE — public model demo + model card (judges can try it)
  KEEP-ALIVE: CF Worker cron */10 + Val Town 15-min + UptimeRobot alerts + GH-Actions restart job
```

**Failure-mode guarantee:** if Modal dies → app unaffected (on-device). If HF sleeps → demo unaffected (pinger warms it; public demo is optional garnish). If your VPS dies → nothing happens, it was never in the path. If Supabase pauses → unpause on first request; weekly cron prevents. The ONLY hard dependency of the live demo is the phone itself + Supabase/CF (both free-tier-forever grade).

---

## PART 2 — WHY THE APP FEELS BAD TODAY (root causes found in code)
| Symptom | Root cause (verified in code) |
|---|---|
| Different results for the same image | On-device "detection" is a filename-pattern stub with hardcoded boxes (`object_detection_service.dart:88`); "OCR" is fabricated from the product registry, not pixels (`ocr_service.dart:58`); barcode decode is filename-based (`barcode_service.dart:66`) |
| MRP in different positions breaks it | Even the live-VPS path measured FIXED pixel fixtures (`mrp_px=21.03` etc., `backend/app/main.py:618`) — actual text location was never read |
| ~2-min workflow | 2 photo steps × multipart upload over mobile network (4 s timeout each) + retake loops + multi-screen navigation; zero on-device inference exists |
| Credibility risk | Sections 5/6/7/9/12/13/14 of the 16-section audit hardcode PASS with invented values (`real_scan_engine.dart`) — a judge probing for 5 min would find this |
| Verdict flip-flop | Plain `>=` comparison with no ±0.30 mm borderline state (`measurement_service.dart:56`) |

---

## PART 3 — THE SMOOTH UX BLUEPRINT ("feels amazing to judges")

### 3.1 The new flow: from ~2 minutes → **under 1.5 seconds**
| Today | Target |
|---|---|
| Photo 1 back → upload → VPS → retake loop → Photo 2 front → upload → review → report | **One live screen:** camera preview with real-time YOLO overlay → auto-capture when coin+packet stable → ML Kit OCR on the same frame → verdict in <1.5 s, fully offline |

Key mechanics:
- **Live overlay**: `camera` plugin (already a dependency) streams preview frames → `tflite_flutter` `IsolateInterpreter` (XNNPACK) → 5–10 FPS boxes for coin/packet/barcode on mid-range phones (model is 6.19 MB FP16; ~70 ms/inference CPU)
- **Auto-capture gate**: fire shutter automatically when coin conf >0.5 AND packet detected AND boxes stable for N consecutive frames → haptic tick + shutter sound → zero retakes
- **Guided hints**: overlay text "move closer", "coin flat, full circle visible" driven by the existing image-quality checks
- **Barcode**: `mobile_scanner` (autoZoom, `returnImage`) scans EAN-13 live; back-photo becomes an optional guided step, not a blocking one
- **Weight entry stays manual** (legally correct: officer + calibrated scale — per AGENTS.md no-fake-claims rule) as a single quick numeric pad after verdict
- **Background sync**: audit pushes to Supabase after verdict; queue if offline — UI never waits on network

### 3.2 Verdict presentation (deterministic + impressive)
- Animated **mm gauge** with the statutory minimum marked and the **±0.30 mm uncertainty band** drawn; a distinct **BORDERLINE — REVIEW** state whenever `|measured − required| ≤ 0.30` (hysteresis kills flip-flop)
- Determinism chip: "SHA-256 evidence hash" + "same image → same verdict" (real once inference is real)
- FAIL: crimson banner + Section 36 indicative compounding band (₹15k–₹25k) + exact rule reference — this is the wow moment for a legal-tech judge
- 16-section report as an **animated timeline**, one-click **PDF dossier** (server-side on Modal, optional), QR "audit receipt" with the photo hash chain

### 3.3 Live dashboard wow (all free)
- Cloudflare Pages hosts the control room (existing 83 KB static HTML upgraded or rebuilt)
- **Supabase Realtime** = the moment the officer locks an audit, the dashboard **map pin drops live + KPI counters tick up in front of the judges** — this replaces the dead VPS WebSocket and is genuinely impressive in person
- Add: live audit feed, repeat-offender board, district heatmap, **"CLOUD: ONLINE" health chip** fed by the keep-alive pingers, model-version badge (`yolov8n-rdd-v2-fp16` after retrain)
- Keep the government-professional identity (AGENTS.md): smoothness comes from **speed + motion + live data**, not neon/emoji/gradient soup

### 3.4 Judge-facing garnish (free credibility)
- **HF ZeroGPU Gradio Space**: upload a package photo → see detections — public, pinger-kept-warm, linked in the deck's references slide
- **HF model card** for the retrained model + dataset manifest (licenses cleaned: replace the `UNVERIFIED-WEB-REVIEW` barcode set)
- APK + live dashboard URLs in the deck; rehearsed offline mode (works with WiFi off — "the law doesn't need the cloud")

### 3.5 Verified Flutter plugin stack (pub.dev, checked today)
| Plugin | Version | Status | Note |
|---|---|---|---|
| `tflite_flutter` | 0.12.1 | tensorflow.org verified publisher, 910 likes, 63k dl/wk | Needs Android **API 26+** → bump `minSdk` 24→26 (trivial); XNNPACK + IsolateInterpreter supported |
| `google_mlkit_text_recognition` | 0.17.1 | Active (46 days), 150 points, 290k dl/wk | Latin + **Devanagari** (add gradle dep) — real blocks/lines/elements boxes |
| `mobile_scanner` | 7.4.2 | Very active (19 days), 160 points, 1.66M dl/wk | ML Kit barcodes, EAN-13, autoZoom, returns captured frame — can replace the camera plugin for the scan step |
| `camera` | 0.11.0+2 (already in pubspec) | — | Live preview frames for the YOLO overlay |

---

## PART 4 — RISKS & DEMO-DAY FAILURE MODES
| Risk | Mitigation |
|---|---|
| Modal overage beyond $30 credit | Keep scale-to-zero or set a workspace budget; usage estimate: 0.125-core always-on ≈ $4–5/mo, demo bursts negligible. Overage needs payment info — set budget cap at signup |
| HF ZeroGPU requires account 30+ days old | Check `crazylemonade` account age NOW; if new, it matures by Stage-III; Modal covers backend meanwhile |
| Supabase free pauses after 1 idle week | CF cron pings REST endpoint weekly (already in the pinger design); demo-day warm-up hits it once |
| HF Space sleeps anyway (48 h) | 4 independent pingers + GH-Actions restart-via-API resurrection |
| Render backup option (if ever needed) | Free = 512 MB, 15-min spin-down, 1-min cold wake; pinged every 10 min keeps it alive within the 750 h/mo allowance — only a fallback |
| Cold wake right before demo | Checklist: warm all URLs 15 min before; dashboard shows ONLINE chips so you SEE the state live |
| Phone thermal / camera hiccups | On-device inference is CPU-tiny (6 MB model); adaptive frame skipping; rehearsed offline path |
| minSdk bump 24→26 | Near-zero device impact in 2026 (Android 8+) |
| Ultralytics AGPL-3.0 | Demo/research OK; disclose in deck; commercial would need license — honest IPR slide material |
| Judges probe the old fake sections | Phase-1 rebuild makes every displayed check real or explicitly "MANUAL ENTRY" — biggest credibility fix of all |

---

## PART 5 — EXECUTION ORDER (for when you say "build")
| Phase | Work | Why first |
|---|---|---|
| 0 (½ day) | Create free accounts now: Modal, Val Town, CF, new Supabase project (+schema SQL), HF Space placeholders. Aging starts immediately (ZeroGPU 30-day rule) | Unblocks everything, costs nothing |
| 1 (2–3 days) | **Real on-device pipeline**: tflite_flutter + ML Kit OCR + mobile_scanner + anchored measurement + borderline hysteresis; single-screen live scan UX | This is what makes the app "fully real" and fast |
| 2 (1–2 days) | Supabase rewire (new keys, Realtime channel) + dashboard on CF Pages + health chips | Live wow layer, VPS-independent forever |
| 3 (½ day) | Keep-alive stack: CF cron Worker + Val Town + UptimeRobot + GH-Actions restart | Demo reliability |
| 4 (1–2 days) | Model retrain on free Colab (real photos, hard-positives, nutrition panels) → FP16 export → swap 3 copies → bump version | Robustness on unseen packets |
| 5 | Rehearsals + Stage-III/IV evidence capture + deck updates (TRL 4→6, live-demo screenshots) | SEVA scoring |

**Bottom line:** a genuinely ₹0/month, fully-functional, VPS-independent demo is possible. The app does everything on-device; Supabase+Cloudflare give free 24/7 auth, data and hosting; Modal/HF add free optional cloud depth; four free pingers keep it all warm; your VPS never enters the critical path.

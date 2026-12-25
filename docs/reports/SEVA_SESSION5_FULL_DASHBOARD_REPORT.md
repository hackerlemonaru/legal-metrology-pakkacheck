# SESSION 5: FULL DASHBOARD + PHOTOS + E2E VERIFIED — 04 Oct 2026

## Dashboard URL: **https://legalmetrology-control-room.renu8059r.workers.dev**

---

## 1. WHAT'S WORKING E2E (verified on-device just now)

| Feature | Status | Evidence |
|---|---|---|
| App → scan → calibrate | ✅ | 193.3px, 0.13966 mm/px, ring 0.60 |
| App → OCR → officer review | ✅ | Real text: "Mfg By: Tata Consumer Products Ltd.", PIN 700020 |
| Weight/price validation | ✅ | Blocks empty fields |
| Report generation (16 sections) | ✅ | 19/0/0/1/2 COMPLIANT |
| LOCK → photo upload to Supabase Storage | ✅ | 2 photos, HTTP 200 |
| LOCK → sync to dashboard | ✅ | AUD-2026-364533 + AUD-2026-536989 both visible |
| Photo URLs in dashboard API | ✅ | Both audits have `evidence_photo_urls` with 200 responses |
| Dashboard deployed | ✅ | CF Worker live with consumer section + photos + full report modal |

## 2. DASHBOARD FEATURES (all live)

### Full Report Modal (click "VIEW FULL REPORT" on any audit)
- Navy header with audit number, product, verdict, timestamp
- 4 KPI boxes (Passed / Failed / Warnings / Compounding)
- **Evidence photos** — grid with BACK/FRONT/SIDE labels, click-to-zoom
- **Location map** — mini Leaflet map with pin at the audit's GPS coordinates
- **All 16 statutory sections** — expandable accordion with status icons (green/red/gray/yellow), observed/required values, why-explanations, rule references
- **Calibration details** — scale ratio, ring ratio, PDP area, model version
- **Evidence hash chain** — Front/Back SHA-256, locked timestamp, device info
- **Action buttons** — DOWNLOAD PDF REPORT / SHARE COMPLIANCE STATUS / ESCALATE VIOLATION (red for non-compliant) / CLOSE

### Map Pins (Compliance Heatmap)
- Teardrop-shaped pins (green ✓ for compliant, red ✗ for non-compliant)
- Popup shows: product name, audit number, inspector, location, verdict, photo thumbnail
- **"VIEW FULL REPORT" button** in the popup opens the full 16-section modal
- Map auto-fits to show all pins
- Hover effect (scale up)

### Consumer Scans Section
- Separate pane in the sidebar
- Green "CONSUMER VERIFIED" badges
- Photo thumbnails in cards
- Full report modal on click

### Photo Viewer
- Click any evidence photo → full-screen viewer with chain-of-custody footer
- SHA-256 verified note

## 3. PHOTO UPLOAD PIPELINE (verified)

```
Phone app → lock audit →
  → evidence photos read from local storage →
  → uploaded to Supabase Storage 'evidence' bucket (secret key auth) →
  → public URLs generated →
  → URLs included in VPS broadcast payload →
  → dashboard API returns `evidence_photo_urls` →
  → dashboard renders photo thumbnails + full-screen viewer →
  → map popup shows first photo →
  → full report modal shows all photos
```

## 4. MODAL BACKEND STATUS

**Modal workspace is DISABLED** (ran out of $1 credit). Currently using temp VPS (139.84.166.142).

### Options (user decision needed):
1. **Pay ₹50 on modal.com** → unlocks $30/month → reliable backend
2. **Multiple Modal accounts** — each gives $1 credit → user provides multiple API keys → I build a key-rotation system
3. **On-device only** — TFLite model runs standalone on phone (code is rewritten with direct pixel manipulation, but needs debugging — the current debug build shows the model loading but the VPS path takes priority when VPS is available)
4. **Keep temp VPS** for now

### On-Device TFLite Status:
The preprocessing has been rewritten without Canvas/PictureRecorder (direct pixel copy). Debug logging added. The model loads and runs (logcat shows XNNPACK delegate). However, the on-device path only activates when the VPS is unreachable — since the VPS is currently working, the on-device path hasn't been fully tested. **To test the on-device path standalone**, we need to make the VPS unreachable (or add a setting to force on-device mode).

## 5. FILES CHANGED THIS SESSION

```
M  mobile/lib/services/cv/object_detection_service.dart     (rewritten: direct pixel, debug logging, no Canvas)
M  mobile/lib/services/supabase_service.dart               (evidence_photo_urls in VPS payload)
M  web/index.html                                            (full dashboard enhancement)
M  deploy/cloudflare/public/index.html                       (updated)
M  deploy/cloudflare/index.js                                (VPS switched to temp)
```

## 6. APK INFO
- **Built:** 124.3 MB release APK
- **Backend:** CF Worker → temp VPS (139.84.166.142)
- **Supabase:** spostytnykckkzfvphcy (evidence bucket working)
- **Secret key passed:** via `--dart-define=SUPABASE_SECRET_KEY`

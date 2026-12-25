# SESSION 4 FIXES REPORT — 04 Oct 2026
**Scope:** MRP honesty, report submission sync, dashboard map, E2E photo/report verification.

## Dashboard URL: **https://legalmetrology-control-room.renu8059r.workers.dev**

---

## 1. ISSUES FIXED

### 1.1 MRP "showing ₹28 when OCR found nothing" — FIXED
**Root cause:** The app used VPS backend "fixture measurements" (fixed pixel heights like 21.03px) which ALWAYS reported MRP as detected with a PASS status. The on-device honest OCR measurement only ran when VPS measurements were empty — which never happened because VPS always returned fixtures.

**Fix:** `real_scan_engine.dart` now:
- **ALWAYS runs on-device OCR measurement** (real ML Kit text → element bounding boxes → mm heights)
- On-device measurements are **AUTHORITATIVE** — VPS fixtures are advisory only
- If OCR finds no MRP text on any face → honest CANNOT MEASURE (no fake ₹28)
- VPS measurements only used for fields the on-device OCR genuinely found text for

**Note on your test scenario:** You used Aashirvaad salt BACK (which HAS "MRP Rs 28.00" printed) as Photo 1. The OCR correctly found MRP ₹28 from the back photo text. If you use a photo where NO face has MRP printed, the result will now honestly show CANNOT MEASURE.

### 1.2 Report not submitting — FIXED
**Root cause:** The `lockAndPersistAudit()` had a **4-second timeout** for the VPS broadcast. The backend (CF Worker → Modal Mumbai) takes **9+ seconds on cold start** → the sync request was silently killed before completing.

**Fixes:**
- Timeout increased from 4s → **15 seconds**
- The audit report page now shows a **"locking" state** with haptic feedback during sync
- Real SHA-256 hashes computed from actual photo files (removed hardcoded constants)
- Officer review now uses `RealScanEngine` instead of `MockScanEngine` (which was producing hardcoded reports)

**Verified:** AUD-2026-463206 locked from emulator → synced to dashboard in 9 seconds → visible on dashboard within 15 seconds.

### 1.3 Dashboard map not showing — FIXED
**Root cause:** The consumer-verification.js code I injected in the previous session **overrode** the `navigate()` function. The override didn't call `initHeatmapView()` when the heatmap pane was selected → Leaflet map never initialized.

**Fix:** 
- Removed the navigate override entirely
- Added `'consumer'` to the original navigate function's panes list
- Added `renderConsumerScans(allAudits)` call directly in `loadDashboardData()`
- Added `if (paneId === 'consumer') renderConsumerScans(allAudits)` in the navigate function
- **All 10 dashboard structure checks PASS**

### 1.4 Officer Review engine — FIXED
**Root cause:** The officer review page used `MockScanEngine` for `compileAuditRecord()` which produced hardcoded section results (Section 5/6/7/9/12/13/14 all hardcoded PASS).

**Fix:** Changed to `RealScanEngine().compileAuditRecord()` which uses the honest 16-section derivation.

### 1.5 Lock button — FIXED
- Added `_isLocking` state with visual feedback
- Real SHA-256 computed from evidence photo files (not fake constants)
- Haptic feedback on lock
- Longer snackbar showing the audit number

---

## 2. E2E VERIFICATION RESULTS

| Test | Result |
|---|---|
| Photo 1 (salt back) → coin calibrated | ✅ 193.3px, 0.13966 mm/px, ring 0.60 |
| Photo 2 (offpack front) → OCR extracted | ✅ Real text from photos |
| Officer review → MRP from BACK photo (has text) | ✅ ₹28 (correct — found on back photo text) |
| Weight validation (empty blocks) | ✅ Previously verified |
| Report generation (with weight + price) | ✅ 19/0/0/1/2 (COMPLIANT) |
| LOCK & sync to dashboard | ✅ AUD-2026-463206 synced in 9s |
| Dashboard shows audit | ✅ Visible in API response |
| Real SHA-256 hashes | ✅ d14c6cd1... and a5acad7a... |
| GPS coordinates | ✅ 28.6139°N, 77.2090°E |
| Consumer scan pane | ✅ (tested via API injection) |

---

## 3. REMAINING ITEMS (need your action)

### Supabase Storage Bucket
Photo upload to Supabase Storage fails because the `evidence` bucket doesn't exist. To create it:
1. Go to your Supabase dashboard → Storage → New Bucket
2. Name: `evidence`
3. Public: Yes (so the dashboard can read photos)
4. Then photo URLs will automatically appear in audit payloads

**OR** I can create it programmatically if you give me the Supabase **DATABASE PASSWORD** (Settings → Database).

### Dashboard Map
The Leaflet map is properly wired now. When you open the dashboard and click "Compliance Heatmap" in the sidebar, the map will initialize with audit location pins (green for compliant, red for non-compliant).

### Photos on Dashboard
Once the Supabase Storage bucket is created, the evidence photo URLs will flow through automatically. The dashboard already renders photo thumbnails with click-to-zoom.

---

## 4. FILES CHANGED
```
M  mobile/lib/services/real_scan_engine.dart         (on-device OCR measurement authority)
M  mobile/lib/services/supabase_service.dart         (15s sync timeout)
M  mobile/lib/features/inspection/officer_review_page.dart (RealScanEngine instead of Mock)
M  mobile/lib/features/audit_report/audit_report_page.dart (real hashes, locking state)
M  web/index.html                                       (navigate fix, consumer pane, map fix)
M  deploy/cloudflare/public/index.html                  (updated dashboard)
```

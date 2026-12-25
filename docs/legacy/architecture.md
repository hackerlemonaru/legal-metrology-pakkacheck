# Architecture & Implementation Blueprint
## SIH26034 — Legal Metrology Packaging Auditor

---

## 1. System Overview

The SIH26034 Mobile Urban Intelligence and Legal Metrology Packaging Auditor is an Android-first Flutter application engineered for Officers and Inspectors of Legal Metrology across India.

### 1.1 Key Tenets
1. **Government-Professional Aesthetic:** High clarity, calm, institutional design system without decorative gimmickry, emojis in buttons, or neon highlights.
2. **Deterministic Law Engine:** 100% fidelity to the Legal Metrology (Packaged Commodities) Rules, 2011 as amended up to 2026.
3. **Rigorous Calibration:** Single physical reference standard: ₹10 bimetallic coin (27.00 mm nominal diameter).
4. **Offline-Resilient & Tamper-Evident:** Local caching of drafts, append-only locked audit trails with cryptographic SHA-256 evidence hashing.

---

## 2. Layered Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                       │
│  (Material 3, Institutional Theme, Route Guards, Features)   │
├─────────────────────────────────────────────────────────────┤
│                    Application Layer                        │
│  (State Notifiers, Form Controllers, Mock & Real ScanEngine)│
├─────────────────────────────────────────────────────────────┤
│                      Domain Layer                           │
│  (Entities, Legal Rules Engine, MPE Tables, Compounding)    │
├─────────────────────────────────────────────────────────────┤
│                      Data Layer                             │
│  (Supabase Auth & PostgREST, Local Persistence, Permissions)│
└─────────────────────────────────────────────────────────────┘
```

---

## 3. Data Flow & Inspection Lifecycle

```
[Inspector Home]
       │
       ├── Assigned Task ──► [Product Detail] ──┐
       │                                       │
       └── Unscheduled Check ──────────────────┼──► [Inspection Session]
                                               │    (Photo 1: Back + ₹10)
                                               │    (Photo 2: Front + ₹10)
                                               │    (Optional: + Add Evidence)
                                               │
                                               ▼
                                      [ScanEngine Pipeline]
                                       • Coin Refinement & Calibration
                                       • OCR & Line Item Extraction
                                       • Rule 6, 7, 8, 9, 11, 18 Checks
                                               │
                                               ▼
                                      [Audit Report Screen]
                                       1. OVERALL AUDIT
                                       2. AUDIT VIOLATIONS
                                       3. DETAILED AUDIT (16 Sections)
                                               │
                           ┌───────────────────┴───────────────────┐
                           ▼                                       ▼
                     [RE-DO SCAN]                           [LOCK EVIDENCE]
                  (Return to capture)                    (SHA-256, GPS, IST)
                                                                   │
                                                                   ▼
                                                            [History Vault]
```

---

## 4. Legal Metrology Rules Engine (`core/law/rules_engine.dart`)

### 4.1 Rule 7: Font & Numeral Height Table-I (Post-GSR 629(E) 2017)
- PDP ≤ 50 cm²: **1.0 mm** (Normal) / **1.5 mm** (Formed/Moulded)
- 50 < PDP ≤ 100 cm²: **1.5 mm** / **3.0 mm**
- 100 < PDP ≤ 500 cm²: **2.5 mm** / **4.0 mm**
- 500 < PDP ≤ 2500 cm²: **4.0 mm** / **6.0 mm**
- PDP > 2500 cm²: **6.0 mm** / **6.0 mm**

### 4.2 First Schedule: Maximum Permissible Error (MPE) Table-I (9 Rows)
1. 0 to 50 g: **9.0%**
2. 50 to 100 g: **4.5 g fixed**
3. 100 to 200 g: **4.5%**
4. 200 to 300 g: **9.0 g fixed**
5. 300 to 500 g: **3.0%**
6. 500 to 1000 g: **15.0 g fixed**
7. 1000 to 10,000 g: **1.5%**
8. 10,000 to 15,000 g: **150.0 g fixed**
9. > 15,000 g: **1.0%**

*Rounding rule (Para 1(2)):* For declared quantity ≤ 1000 g/ml, rounded to nearest 0.1 g/ml; for > 1000 g/ml, rounded up to next whole g/ml.

### 4.3 Rule 9(4): Language Standard
Hindi in Devanagari script **OR** English. Additional languages permitted in addition without penalty.

### 4.4 Rule 9(6): Misleading Quantity Words
Banned tokens: `minimum`, `not less than`, `average`, `approx`, `about`, `approximately`.

### 4.5 Rule 18(2): Price Discipline
`Selling Price > MRP` triggers non-compliance under Rule 18(2).

---

## 5. Security & RBAC Configuration

- `CONTROLLER`: Statewide oversight, all inspections, all users.
- `ASSISTANT_CONTROLLER`: District/assigned zone jurisdiction.
- `INSPECTOR`: Field execution, assigned tasks, unscheduled checks.
- Public Registration: Restrictive guard allowing only `INSPECTOR`.
- Immutability: Deletions on locked records blocked via Postgres trigger `trg_block_locked_audit_delete`.

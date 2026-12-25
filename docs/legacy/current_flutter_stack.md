# Current Flutter & Supabase Stack Research
## SIH26034 — Legal Metrology Packaging Auditor

*Date: 08 September 2026*

---

## 1. Verified Official Architecture & Ecosystem (2026 Standards)

### 1.1 Flutter & Material 3 (Government-Professional Identity)
- **Theme Standard:** Material 3 (`useMaterial3: true`) with light government-grade styling:
  - Surface: Pure White `#FFFFFF` and Subtle Neutral Canvas `#F8FAFC`.
  - Primary Accent: Restrained Institutional Blue `#0F2B5B` / `#1E3A8A`.
  - Institutional Accent: Subtle Gold `#B45309` / `#D97706`.
  - Strict Status Palette:
    - PASS: Forest Emerald `#15803D` / Container `#DCFCE7`
    - FAIL: Signal Crimson `#B91C1C` / Container `#FEE2E2`
    - WARNING / REVIEW: Amber `#B45309` / Container `#FEF3C7`
    - BORDERLINE: Slate Indigo `#3B82F6` / Container `#DBEAFE`
    - CANNOT-MEASURE / UNAVAILABLE: Cool Slate `#64748B` / Container `#F1F5F9`
- **Typography:** Clear, high-contrast, institutional sans-serif with strict semantic scaling.
- **Interactions:** Subtle spring curves (`Curves.easeOutCubic`, 250–350ms duration), smooth expansion cards, non-decorative feedback. Strictly NO emoji buttons or magnifying-glass primary actions.

### 1.2 Supabase Flutter SDK
- **Package:** `supabase_flutter: ^2.8.0`
- **Initialization Pattern:**
  ```dart
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://mkqzkschlajjfhyivrkd.supabase.co'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'sb_publishable_el6SDZETWsK6CZqJ_RHPRg_jITQme9Y'),
  );
  ```
- **Security Rule:** Flutter client uses ONLY publishable/anon key. Never embed service-role secret keys in mobile code.
- **Configuration Delivery:** Provided via `--dart-define` / `--dart-define-from-file` or secure runtime configuration abstraction.

### 1.3 Permissions & Device Access
- **Permissions Package:** `permission_handler: ^13.0.2`
- **Managed Permissions:**
  - `Permission.camera`: For high-resolution package & ₹10 coin capture.
  - `Permission.locationWhenInUse`: For GPS geotagging on immutable audit evidence.
  - `Permission.notification`: For inspection assignments & sync status updates.
- **Onboarding Flow:** Intercepts first app launch before auth/home. Handles `granted`, `denied`, and `permanentlyDenied` (routing to system settings gracefully).

---

## 2. Discovered Open-Source Repositories & Implementation Patterns

| # | Repository | URL | Learnings & Reusable Patterns | License | App Layer / Component |
|---|------------|-----|-------------------------------|---------|-----------------------|
| 1 | **Supabase Flutter User Management** | `https://github.com/supabase/supabase/tree/master/examples/user-management/flutter-user-management` | Clean session management, reactive auth state stream listener, profile row upsert, avatar/storage upload. | Apache 2.0 | `features/auth`, `services/supabase` |
| 2 | **Flutter Official Samples (Compass/M3)** | `https://github.com/flutter/samples` | Material 3 adaptive light/dark theming, clean surface elevation, smooth navigation transitions. | BSD-3-Clause | `theme/`, `widgets/` |
| 3 | **Baseflow Permission Handler** | `https://github.com/Baseflow/flutter-permission-handler` | Clean async permission requests, rationale dialogs, handling permanently denied statuses on Android 13/14/15. | MIT | `services/permissions/`, `features/onboarding/` |
| 4 | **Flutter Offline-First Architecture Pattern** | `https://github.com/felangel/bloc` / Riverpod StateNotifier Patterns | Repository pattern with local fallback and sync queue, immutable state contracts. | MIT | `core/`, `features/tasks/`, `features/history/` |
| 5 | **Google MLKit Flutter Platform Bridge** | `https://github.com/flutter-ml/google_ml_kit_flutter` | High-performance image buffer conversion, Latin + Devanagari dual OCR pipeline contracts. | MIT | `services/scan/`, `features/inspection/` |

---

## 3. Architecture Blueprint: Feature-First Clean Architecture

```
lib/
├── app/
│   ├── app.dart                   # MaterialApp.router with Theme and Providers
│   └── app_config.dart            # Environment variables and config injection
├── core/
│   ├── constants/                 # Legal constants (Rule 6, Rule 7, Rule 9, MPE tables)
│   ├── errors/                    # Domain failures and exceptions
│   ├── law/                       # Authoritative legal metrology rules engine (5-row Rule 7, 9-row First Sched.)
│   └── network/                   # Network connectivity observer
├── features/
│   ├── auth/                      # Login, Inspector-only public registration, RBAC state
│   ├── onboarding/                # Clean 3-step permission setup (Camera, Location, Notifications)
│   ├── home/                      # Inspector landing, Empty state, 3-dot menu
│   ├── tasks/                     # My To-Do list, 1 seeded demo task (Tata Salt 1kg)
│   ├── unscheduled_check/         # Unscheduled Check entry (created_from: UNSCHEDULED_CHECK)
│   ├── inspection/                # Photo 1 (Back + coin) -> Photo 2 (Front + coin) -> Add Evidence
│   ├── audit_report/              # Complete 16-section audit report with exact legal hierarchy
│   ├── history/                   # History of submitted/locked inspections
│   ├── drafts/                    # In-progress inspection drafts
│   └── settings/                  # Inspector profile, theme, calibration override
├── models/                        # Typed domain entities (Product, Task, AuditRecord, CheckResult)
├── routing/                       # App routing and role-based guards
├── services/
│   ├── supabase/                  # Supabase Auth, PostgREST client, and Storage service
│   ├── permissions/               # Permission handler abstraction
│   ├── scan/                      # ScanEngine interface + MockScanEngine implementation
│   └── storage/                   # Local key-value and draft persistence
├── theme/                         # Government-Professional light/dark Material 3 design system
└── widgets/                       # Reusable institutional UI components (Badges, Cards, Buttons)
```

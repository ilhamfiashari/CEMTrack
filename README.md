# CEMTrack

[![CI](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/ci.yml/badge.svg)](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/ci.yml)
[![Security](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/security.yml/badge.svg)](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/security.yml)
[![Weekend maintenance](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/weekend-auto-maintenance.yml/badge.svg)](https://github.com/ilhamfiashari/CEMTrack/actions/workflows/weekend-auto-maintenance.yml)
[![Latest Release](https://img.shields.io/github/v/release/ilhamfiashari/CEMTrack?label=CEMTrack&color=148A2E)](https://github.com/ilhamfiashari/CEMTrack/releases/latest)
[![Production Web](https://img.shields.io/website?url=https%3A%2F%2Fcemtrack.id&label=cemtrack.id&up_message=online)](https://cemtrack.id)

A full-stack **Smart GPS Vehicle Carbon Emission Tracking Platform** (**CO₂**, **CH₄**, **N₂O**), running in production at [cemtrack.id](https://cemtrack.id) and as a cross-platform **Flutter application (v1.7.1)** for **Android, iOS, and Web**. CEMTrack combines real-time GPS & Android hands-free Auto-Drive tracking, dual-layer client/server **anti-GPS-spoofing protection**, Euro-class IPCC AR6 GWP100 emission modeling, an air-gapped pure-NumPy **LSTM & N-BEATS** multi-horizon emission forecasting engine with **SHAP XAI** attribution, a 30 fps **Living Lakeside Weather UI**, PDF reporting, and zero-trust **WebAuthn Passkey / TOTP / Email-OTP MFA** — all engineered on a hardened single-VPS Docker stack.

---

## Key Capabilities & Innovations

| Capability | Description |
| --- | --- |
| **Real-Time GPS & Android Auto-Drive** | Live foreground GPS telemetry with speedometer, route recording (up to 2,000 waypoints/trip), and hands-free Android **Auto-Drive** (`DriveDetection.kt` + `DriveDetector`) that automatically starts measuring when driving a car/motorbike and stops when parked — ignoring walking and cycling, even with the screen off. |
| **Dual-Layer Anti-GPS-Spoofing Guard (v1.7.1)** | Client-side `LocationGuard` blocks OS mock-location flags (`isMocked`) and physically impossible teleport jumps ($> 70\text{ m/s}$), while server-side `TripPlausibilityService` independently rejects implausible average speeds ($> 200\text{ km/h}$) or route-distance discrepancies with HTTP `422` and logs `TYPE_FAKE_GPS` alerts to the Admin Security Console. |
| **Multi-Gas IPCC AR6 Emission Modeling** | Computes trip-level **CO₂**, **CH₄**, and **N₂O** from vehicle fuel class (*Bensin* / *Solar*), engine category, and Euro 2/3/4 emission factors, aggregated into composite **CO₂e** via IPCC AR6 GWP100 weighting consistently across Flutter and Laravel. |
| **Dual Deep-Learning AI Forecasting & XAI** | Internal air-gapped FastAPI service executes pure-NumPy **2-layer Stacked LSTM** and **3-stack Doubly-Residual N-BEATS** networks (`cemtrack_models.npz`, zero TensorFlow runtime overhead) over $24 \times 23$ sliding windows for petrol and diesel fleets to produce 48-step recursive multi-gas forecasts plus **SHAP XAI** feature importance. |
| **Living Lakeside Weather UI** | Adaptive 30 fps lakeside scene across onboarding, login, user overview, and admin console whose lighting, clouds, rain, fog, boat motion, and vehicle lights respond dynamically to real-time clock and weather — automatically scaling down or pausing for low-end devices, open keyboards, or reduced-motion accessibility. |
| **Trip History, Route Maps & PDF Export** | Paginated trip history with concurrent Nominatim reverse-geocoding (with device-geocoder & coordinate fallbacks), server-rendered Geoapify static route previews, external Google Maps handoff, per-vehicle comparison charts, and one-tap **PDF export** for statistics and filtered trip reports. |
| **Zero-Trust Auth, MFA & Anomaly Defense** | Laravel Sanctum Bearer tokens with idle & 30-day expiry, Google Sign-In, optional **WebAuthn Passkeys**, TOTP authenticator, HMAC **Email OTP**, 10-attempt atomic MFA lockout, single-use SHA-256 password reset tokens, **IP-history Login Anomaly Alerts** (one-tap *"This was me"* or revoke all sessions), and EXIF/GPS-stripped photo uploads. |
| **Executive Admin & Security Governance** | Dedicated admin console featuring Eco Score & daily visit analytics, user/vehicle/role lifecycle management, CMS editors (*About*, *FAQ*, *Eco Tips*, *Emission Insights*, *Privacy Policy*, *Maintenance Mode*), **Security & Access** RBAC/session/policy governance, and Superadmin database backups. |

---

## System Architecture & Algorithmic Methodology

All architectural, algorithmic, and DevSecOps workflows are documented as reproducible schematics grounded directly in the production codebase.

### 1. Multi-Tier System Architecture & Defense-in-Depth Topology

![Figure 1: Multi-Tier System Architecture and Defense-in-Depth Topology of CEMTrack](docs/diagrams/fig1-system-architecture.svg)

Production runs on a hardened AlmaLinux 10.2 VPS (SELinux enforcing, `firewalld`, key-only SSH, `dnf-automatic`, host Certbot TLS 1.2/1.3 + HSTS) orchestrating four Docker containers (`nginx` non-root 1.30, `app` PHP 8.5-FPM, `db` MariaDB 10.11, and `ai` FastAPI/NumPy) with read-only root filesystems and `cap_drop: ALL`. Both MariaDB and the AI inference service sit strictly on an internal Docker bridge with zero public port exposure; Laravel authenticates to `/predict` using a fail-closed shared `X-Internal-Token`. See [`deploy/docker/HARDENING.md`](deploy/docker/HARDENING.md).

### 2. Integrated Algorithmic Methodology Pipeline

![Figure 2: Integrated Algorithmic Methodology Pipeline of CEMTrack](docs/diagrams/fig2-methodology-pipeline.svg)

- **(a) Auto-Drive Sensor Fusion & Dual-Layer Anti-GPS-Spoofing:** Android motion recognition (`DriveDetection.kt`) lowers the GPS hold threshold from $20\text{ km/h}$ ($8\text{ s}$) to $12\text{ km/h}$ ($4\text{ s}$) while suppressing walking/bicycle motion. During recording, `LocationGuard` rejects OS-flagged mock coordinates (`isMocked`) and enforces kinematic reachability $d \le 100\text{ m} + \text{acc}_1 + \text{acc}_2 + 70 \cdot \Delta t$ (requiring 3 consecutive consistent samples to settle relocations without counting jump distance). On submission, `TripPlausibilityService` independently verifies $\bar{v} \le 200\text{ km/h}$ and $d \le 1.5 \cdot d_{\text{route}} + 1\text{ km}$ (for trips $\ge 1\text{ km}$), rejecting spoofed payloads with HTTP `422` and logging `TYPE_FAKE_GPS`.
- **(b) Real-Time Multi-Gas Emission Estimation:** Haversine distance $d$ across validated GPS samples is multiplied by Euro 2/3/4 fuel-and-class emission factors ($\text{EF}_{\text{CO}_2}, \text{EF}_{\text{CH}_4}, \text{EF}_{\text{N}_2\text{O}}$) and aggregated into IPCC AR6 GWP100 equivalent emissions:
  $$E_{\text{total}} = 0.1 \cdot \text{CO}_2 + 27.2 \cdot \text{CH}_4 + 273 \cdot \text{N}_2\text{O}$$
- **(c) Dual Deep-Learning Time-Series Forecasting & XAI:** Separate petrol (*Bensin*) and diesel (*Solar*) feature tensors $X \in \mathbb{R}^{24 \times 23}$ are built in `PredictionController` and dispatched to the pure-NumPy runtime (`ai-service/app/inference.py`), which runs either a **2-layer Stacked LSTM** or a **3-stack Doubly-Residual N-BEATS** network (`models/cemtrack_models.npz`) over a 48-step autoregressive rollout with per-gas Min-Max denormalization $\hat{y}_g = y_{\text{norm}}(\max_g - \min_g) + \min_g$ and **SHAP XAI** feature attributions.
- **(d) Zero-Trust Auth & Media Hygiene:** Enforces WebAuthn/TOTP/HMAC Email-OTP authentication with atomic lockouts, evaluates every sign-in against account IP history (`LoginAnomalyService`), strips EXIF/GPS metadata and trailing polyglot bytes from uploads (`PhotoUpload`), and restricts media delivery via allowlisted `/api/media/{directory}/{filename}`.

### 3. DevSecOps Verification, Security Scanning & Deployment Workflow

![Figure 3: DevSecOps Verification, Security Scanning, and Automated Production Deployment Pipeline](docs/diagrams/fig3-cicd-security-workflow.svg)

---

## Latest Interface Showcase (v1.7.1)

Captured directly from the **CEMTrack v1.7.1** Flutter Web build backed by the live Laravel 13 API and FastAPI LSTM/N-BEATS inference service.

### Onboarding & Login — Living Lakeside Weather Scene & Android APK Access

![Landing screen featuring the 30 fps Living Lakeside scene, live clock/weather pill, theme and language controls, and onboarding summary card](docs/screenshots/landing-lakeside.jpg)

![Login screen with email/password authentication, Google Sign-In, Android APK download button, and real-time lakeside backdrop](docs/screenshots/login-lakeside.jpg)

### User Overview — Living Lakeside Hero, Emission Reduction Target & Weekly Metrics

![User home overview with Living Lakeside hero banner, radial emission reduction target gauge, KPI sparkline cards, and weekly CO2/CH4/N2O summary](docs/screenshots/user-home.jpg)

### Real-Time GPS Emission Measurement & Live Map

![Real-time GPS emission measurement screen showing distance, duration, average speed, live CO2e estimation, route map, GPS status, and eco-driving tips](docs/screenshots/user-measure.jpg)

### Trip History, Route Preview & PDF Export

![Trip history dashboard with paginated origin-to-destination trip list, interactive static route map preview, speed/emission metrics, and PDF export](docs/screenshots/user-history.jpg)

### Per-Vehicle Statistics & Multi-Gas Analytics

![Per-vehicle statistics view comparing distance, average speed, CO2, and CH4 across registered vehicles over weekly, monthly, and yearly horizons](docs/screenshots/user-statistics.jpg)

### Account Settings, Two-Factor Authentication & Security Controls

![Settings screen providing password management, email verification status, Two-Factor Authentication (Passkey, TOTP, Email OTP), personal activity log, and preferences](docs/screenshots/user-settings.jpg)

### Admin Console — Executive Dashboard & Fleet Eco Score

![Admin executive dashboard with Living Lakeside banner, fleet-wide Eco Score gauge, user/vehicle/distance KPIs, and diesel vs petrol emission comparisons](docs/screenshots/admin-dashboard.jpg)

### Admin AI Emission Forecasting — LSTM, N-BEATS & SHAP XAI

![Admin AI report screen showing multi-horizon LSTM and N-BEATS CO2/CH4/N2O forecasts, petrol vs diesel breakdown, and SHAP XAI most influential features](docs/screenshots/admin-ai-prediction.jpg)

### Admin Security & Access — RBAC Matrix, Policies & Real-Time Audit Feed

![Admin Security and Access console displaying role permissions matrix, dynamic security policy tabs, active session controls, and live security event stream](docs/screenshots/admin-security.jpg)

---

## Release Highlights

- **v1.7.1:** Dual-layer anti-GPS-spoofing guard (`LocationGuard` + `TripPlausibilityService` + Admin `TYPE_FAKE_GPS` audit logs), streamlined single-place navigation (work screens in bottom nav/sidebar; profile, settings, and sign-out cleanly organized), and instant OTP re-entry after wrong codes.
- **v1.7.0:** Hands-free Android **Auto-Drive** (starts automatically on vehicle motion, stops after parking, ignores walking/cycling, works with screen off), unified post-login iconography & floating navigation bar, full-map measurement speedometer, and persisted route waypoints & max speed.
- **v1.6.0:** Living Lakeside user & admin homepages with real-time clock/weather effects (sunlight, rain, fog, storms, vehicle/building lights), interactive daily charts, mobile-optimized single-screen login/OTP, and `php artisan mail:test` diagnostics.
- **v1.5.0:** Unified CEMTrack brand identity (`#148A2E` / `#0B2347`), adaptive 30 fps lakeside rendering, localhost Google OAuth proxy, and OWASP Top 10:2025 / CWE Top 25 2026 security hardening (single-use `reset_token`, MFA lockouts, EXIF stripping, blocking CSP).

---

## Feature Matrix

- **Drivers & Users:** Real-time GPS & Android Auto-Drive measurement, anti-GPS-spoofing validation, multi-vehicle management (*Bensin* / *Solar*), daily/weekly/monthly/yearly emission recaps, interactive route previews + Google Maps handoff, per-vehicle statistics, **PDF report export**, emission insights, eco tips, and personal activity history.
- **Security & Accounts:** Email/password & Google OAuth, optional **WebAuthn Passkeys**, TOTP authenticator, HMAC **Email OTP**, recovery codes, IP-history **Login Anomaly Alerts**, single-use SHA-256 password reset tokens, and EXIF/GPS-stripped uploads.
- **Admin & Superadmin:** Executive dashboard with fleet Eco Score & daily visit charts, **AI Emission Forecasting (LSTM & N-BEATS + SHAP XAI)**, user/role/vehicle management, CMS (*About*, *FAQ*, *Eco Tips*, *Emission Insights*, *Privacy Policy*), **Security & Access** console (RBAC, dynamic policies, cross-user session revocation, login attempts, fake-GPS audit feed), maintenance mode, bug reports, upload settings, and database backups.
- **Localization & Theme:** Full **Indonesian (`ID`)** and **English (`EN`)** localization via `flutter gen-l10n` with Light, Dark, and System themes.

---

## Technology Stack

| Layer | Technologies |
| --- | --- |
| **Frontend (Web, Android, iOS)** | Flutter 3.47.8 (Dart 3.13.7), BLoC/Cubit, GoRouter, GetIt, Dio, Freezed, `geolocator`, `flutter_foreground_task`, `pdf` + `printing`, WebAuthn JS Interop, `flutter gen-l10n` |
| **Android Auto-Drive** | Native Kotlin `DriveDetection.kt` motion recognition + `DriveDetector` speed-hold state machine + foreground service |
| **Backend API** | Laravel 13, PHP 8.5-FPM (production image), Laravel Sanctum, MariaDB 10.11, `web-auth/webauthn-lib`, `spomky-labs/otphp`, `google/auth` |
| **AI Inference Service** | FastAPI (Python 3.12), pure NumPy (`cemtrack_models.npz`), 2-Layer Stacked LSTM & 3-Stack N-BEATS, fail-closed `X-Internal-Token` |
| **Maps, Weather & Geocoding** | Geoapify Static Maps (route previews), Nominatim / OSM (concurrent reverse geocoding), Open-Meteo (live weather), Google Maps (external navigation) |
| **Infrastructure & Hardening** | AlmaLinux 10.2 (SELinux enforcing, `firewalld`), Docker Compose (4 non-root read-only containers, `cap_drop: ALL`), Nginx 1.30, Let's Encrypt TLS 1.2/1.3 + HSTS |
| **DevSecOps & Checking** | GitHub Actions (SHA-pinned), PHPUnit, Flutter Test, Python `unittest` + Hypothesis, Semgrep (OWASP + custom Flutter rules), CodeQL, Gitleaks, Trivy, OSV-Scanner, pip-audit, Zizmor, Hadolint, CycloneDX SBOM, OWASP ZAP, SSLyze, Dependabot |

---

## Repository Structure

| Directory / File | Contents |
| --- | --- |
| [`frontend/`](frontend/) | Flutter app (Android, iOS, Web) — see [`frontend/README.md`](frontend/README.md) & [`frontend/DOKUMENTASI_PENGEMBANGAN.md`](frontend/DOKUMENTASI_PENGEMBANGAN.md) |
| [`backend/`](backend/) | Laravel 13 API, migrations, tests, Postman collection — see [`backend/README.md`](backend/README.md) & [`backend/DOKUMENTASI_API.md`](backend/DOKUMENTASI_API.md) |
| [`ai-service/`](ai-service/) | Air-gapped FastAPI LSTM/N-BEATS inference service — see [`ai-service/README.md`](ai-service/README.md) |
| [`deploy/`](deploy/) | Production Docker Compose, Nginx/PHP configs, hardening & CI/CD docs — see [`deploy/docker/HARDENING.md`](deploy/docker/HARDENING.md) & [`deploy/docker/CICD.md`](deploy/docker/CICD.md) |
| [`security/`](security/) | Custom Semgrep Flutter security rules (`semgrep-flutter.yml`) and runtime/image EOL checker (`check_eol.py`) |
| [`docs/`](docs/) | Architecture SVG diagrams, v1.7.1 UI screenshots, white-box/fuzzing reports, and [`Laporan-Microsoft-SDL-CEMTrack.pdf`](docs/Laporan-Microsoft-SDL-CEMTrack.pdf) |
| [`SECURITY.md`](SECURITY.md) | OWASP Top 10:2025 & CWE Top 25 2026 audit matrix, automated scanning, and vulnerability disclosure policy |

---

## Local Development

```bash
# 1. Backend API (Laravel 13)
cd backend
composer install && cp .env.example .env && php artisan key:generate
touch database/database.sqlite   # or configure MariaDB/MySQL in .env
php artisan migrate --seed
php artisan serve                # http://127.0.0.1:8000

# 2. Frontend (Flutter Web — separate terminal)
cd frontend
flutter pub get
flutter run -d chrome --web-port=5001     # /api forwarded by web_dev_config.yaml

# Or serve the release web build locally (smoothest animation preview)
flutter build web --release
dart run tool/local_server.dart --port=5001 --api=http://127.0.0.1:8000

# 3. AI Inference Service (optional, required for Admin LSTM/N-BEATS forecasts)
cd ai-service
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
AI_INTERNAL_TOKEN=development-token .venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8100
```

> By default, `local_server.dart` proxies `/api` to `https://cemtrack.id` so local web previews work under production CORS rules. Pass `--api=http://127.0.0.1:8000` (or update `frontend/web_dev_config.yaml`) to target a local backend without modifying `network_conts.dart`.

### Android APK & Web Release Build (v1.7.1)

```bash
# Split-per-ABI Android release APKs
cd frontend && flutter build apk --release --split-per-abi

# Publish signed APK + SHA-256 checksum to cemtrack.id
cd frontend && ./scripts/publish_apk.sh
```

---

## Automated Verification, Checking & Deployment

CEMTrack enforces **1,068+ automated tests** across all three runtimes plus continuous static, dynamic, supply-chain, and fuzz checking:

| Suite / Workflow | Coverage & Checks |
| --- | --- |
| **Frontend (`ci.yml`)** | `flutter pub get`, `flutter analyze` (0 issues), **556 Flutter tests** (unit, widget, responsive layouts, MFA/passkey dialogs, route guards, JSON fuzzing) |
| **Backend (`ci.yml`)** | PHP 8.5 + MariaDB 10.11, Argon2id check, **492 PHPUnit tests (5,523 assertions)** including `RouteSecurityInventoryTest`, `EndpointRobustnessTest` (2,300+ malformed requests), `Owasp2025RegressionTest`, `ObjectAuthorizationTest`, `ApiFuzzTest`, `UploadFuzzTest`, `composer audit`, `npm audit --audit-level=high`, Vite build |
| **AI Service (`ci.yml`)** | Python 3.12, **30 tests** covering LSTM/N-BEATS inference shapes, HTTP contracts, fail-closed token auth (`503`/`401`), and Hypothesis property-based fuzzing |
| **Security Suite (`security.yml` + CodeQL)** | **CodeQL** (Actions, C/C++, JS/TS, Python), **Semgrep** (PHP, Python, OWASP Top 10, Secrets, JWT, Docker/Nginx/Actions + custom `security/semgrep-flutter.yml`), **Gitleaks**, **pip-audit**, **OSV-Scanner**, **Trivy** (FS + Docker images), **Zizmor**, **Hadolint**, **CycloneDX SBOM**, randomized-seed **Fuzz Testing**, **EOL & TLS cert expiry guard**, outdated/abandoned dependency audit, and scheduled **OWASP ZAP Baseline** + **SSLyze** against `cemtrack.id` |
| **Weekend Auto-Maintenance (`weekend-auto-maintenance.yml`)** | Runs every Saturday & Sunday at 03:00 WIB: updates vulnerable/outdated Composer, npm, and Flutter dependencies, runs the full test & audit suite, commits verified fixes to `main`, and auto-deploys only on 100% pass |
| **Production Deploy (`deploy.yml`)** | Gated by `ci.yml` on `main`, requires explicit `DEPLOY` confirmation, builds amd64 Docker images & Flutter web bundle, backs up prior release, runs migrations, relabels SELinux, verifies HTTP `200`, and rolls back automatically on failure |

Run the full verification suites locally:

```bash
(cd frontend && flutter analyze && flutter test --coverage)
(cd backend && php artisan test && composer audit)
(cd ai-service && python3 -m unittest discover -s tests -v)
```

---

## Reporting a Vulnerability

Please do not open public issues for security vulnerabilities. Follow the responsible disclosure process in [`SECURITY.md`](SECURITY.md) or use GitHub **Private Vulnerability Reporting**.

## Copyright

© 2026–2027 [CEMTrack](https://cemtrack.id) · [Ilham Firman Ashari](https://ilhamfirmanashari.my.id)

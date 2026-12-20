<div align="center">
  <img src="web/icons/Icon-192.png" alt="Car Manager Icon" width="96" height="96" />
  <h1>Car Manager</h1>
  <p>
    <strong>Privacy-first mobile app to track vehicle expenses, fuel efficiency, maintenance, insurance, repairs, and carpooling profitability.</strong>
  </p>
  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-%5E3.11.5-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-3DDC84?logo=android&logoColor=white" alt="Android & iOS" />
    <img src="https://img.shields.io/badge/Version-1.2.0-534AB7" alt="Version 1.2.0" />
    <img src="https://img.shields.io/badge/Privacy-Offline--First%20%7C%20Zero%20Trackers-1D9E75" alt="Offline-First & Zero Trackers" />
    <img src="https://img.shields.io/badge/License-PolyForm%20Noncommercial%201.0.0-orange" alt="PolyForm Noncommercial 1.0.0" />
  </p>
</div>

---

**Car Manager** is an offline-first Flutter application designed to keep a complete, structured record of everything related to your vehicles — from daily fuel fill-ups and missing-fill regularization to maintenance reminders, insurance contracts, accident repair quotes, carpooling gains, and automated cloud or local backups.

> **Note:** The application UI and legal documents are currently localized in **French** (`fr_FR`).

---

## Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/01-transactions.png" alt="Transactions Hub" width="240" /><br />
      <sub><strong>Transactions Hub</strong><br />Switch vehicles & log expenses or gains</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/02-fuel-history.png" alt="Fuel History" width="240" /><br />
      <sub><strong>Fuel History</strong><br />Per-fill L/100 km consumption & generated badges</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/03-fuel-analysis.png" alt="Fuel Analysis & Regularization" width="240" /><br />
      <sub><strong>Fuel Analysis &amp; Regularization</strong><br />Automatic missing fill-up detection &amp; estimation</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/04-statistics-finance.png" alt="Financial Statistics" width="240" /><br />
      <sub><strong>Financial Overview</strong><br />Monthly balance &amp; category breakdown charts</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/05-statistics-charts.png" alt="Fuel, Distance & Carpooling Stats" width="240" /><br />
      <sub><strong>Fuel, Mileage &amp; Carpooling</strong><br />Consumption curve, distance &amp; net carpool balance</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/06-backup.png" alt="Backup & Restore" width="240" /><br />
      <sub><strong>Backup &amp; Restore</strong><br />Scheduled Google Drive or local folder backups</sub>
    </td>
  </tr>
</table>

---

## Features

### Multi-Vehicle Garage
- Manage any number of vehicles with license plate, brand, model, year, fuel type, and tank capacity.
- Switch instantly between vehicles across transaction forms and analytics.

### Expenses & Reminders
- **Fuel Tracking** — Record full and partial fill-ups with volume, cost, odometer reading, and receipt attachments.
- **Per-Fill Fuel Analysis & Missing Fill Regularization** — Computes full-to-full consumption segments (`L/100 km`), detects abnormally large odometer gaps (≥ 2× the median interval), and proposes estimated fill-ups clearly marked as generated to keep long-term statistics accurate.
- **Maintenance & Notifications** — Track oil changes, brakes, timing belts, filters, A/C servicing, etc., with date and/or mileage reminders checked daily via background notifications.
- **Insurance Contracts** — Store insurer, contract type, monthly payments (auto-generated on schedule), renewal pricing with 9:00 AM renewal reminders, and claim helpers (portal URL, insurer app launcher on Android, claim PDF, notes).
- **Accident Repairs** — Log detailed repair entries with itemized quote lines (paid/unpaid status), photo galleries (camera + library), document attachments, and one-tap access to your active insurance claim info.

### Income & Gains
- **Carpooling** — Log shared trips with distance, passenger count, departure/arrival autocomplete from past trips, one-tap recent routes, return-trip swap, and live gain per passenger.
- **Employer Fuel Allowance** — Configure recurring monthly fuel allowances with automatic payment generation, per-month overrides (*Adjusted* / *Not paid*), pause, and resume.
- **One-Off Bonuses** — Record free-form vehicle-related gains with descriptions and receipts.

### Statistics & Analytics
- **Flexible Period Filtering** — View metrics over `1 month`, `3 months`, `6 months`, `1 year`, `All time`, or any **Custom date range**.
- **Interactive Charts (`fl_chart`)** — Financial balance (expenses, gains, net balance), expenses & gains by category bar charts, fuel consumption trend line, and time-interpolated monthly/yearly mileage histograms.
- **Carpooling Profitability** — Compares carpool gains against estimated fuel cost per km at the time of each trip, grouped by passenger count, and computes how many passengers are needed to break even.
- **Pinnable Favorites** — Pin your most-used stat cards to the top of the dashboard.

### Privacy-First Storage, Export & Automated Backups
- **100% Local & Offline-First** — Powered by SQLite (`Drift`) with self-repairing schema migrations (v1 → v11). **Zero analytics, zero telemetry, zero ads, and no broad storage/media permissions.**
- **Attachments & Receipts** — Attach invoices, PDFs, and photos to fuel, maintenance, insurance, repairs, and bonuses, with automatic orphan cleanup.
- **Portable ZIP Export / Import** — Full `.zip` export (`data.json` + `attachments/`) and backward-compatible import.
- **Scheduled Automatic Backups** — Daily, weekly, or monthly backups (automatically skipped when data is unchanged; keeps the 5 latest snapshots) to:
  - **Google Drive** using the private `drive.appdata` folder only (cannot view or edit any other Drive files).
  - **A local folder** on Android via Storage Access Framework (SAF).
  - Includes atomic replace-all restore with rollback on failure.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework & Language | [Flutter](https://flutter.dev/) / Dart `^3.11.5` |
| Local Database | [Drift](https://drift.simonbinder.eu/) (`drift` + `drift_flutter`, SQLite) |
| State Management | `provider` + `shared_preferences` |
| Charts | `fl_chart` |
| Background Tasks & Alerts | `workmanager`, `flutter_local_notifications`, `timezone` |
| Export & Backups | `archive`, `file_picker`, `saf_util` / `saf_stream`, `google_sign_in` (`drive.appdata`) |
| Media & Attachments | `image_picker`, `open_filex`, `url_launcher` |

---

## Project Structure

```text
car_manager/
├── lib/
│   ├── database.dart             # Drift SQLite schema (v11) & self-repairing migrations
│   ├── fuel_analysis.dart        # Pure fuel segment calculation & missing-fill detection
│   ├── insuranceManager.dart     # Recurring insurance payment generation & reminders
│   ├── fuelAllowanceManager.dart # Monthly employer fuel allowance scheduler
│   ├── providers/                # CarProvider state & domain orchestration
│   ├── services/                 # Car, export/import, attachments, reminders & backup services
│   ├── pages/                    # Garage, Expenses/Gains, Fuel Analysis, Statistics, Backup, Legal
│   ├── widget/                   # Shared UI components (vehicle selector, attachments, autocomplete)
│   └── legal/                    # In-app legal viewer & license registration
├── test/                         # Unit, migration, backup, legal, and widget tests
├── docs/
│   ├── screenshots/              # App screenshots used in this README
│   ├── sauvegarde_google_drive.md# Google Cloud OAuth setup for Google Drive backup (FR)
│   ├── ios.md                    # iOS build instructions & platform differences (FR)
│   ├── publication_store.md      # France/EU store release checklist (FR)
│   └── legal/                    # Privacy policy, Terms of Use & Legal Notice templates (FR)
├── tool/render_legal.dart        # Static HTML legal page generator
└── Makefile                      # Common Flutter build, analysis & release shortcuts
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** (stable, compatible with Dart `^3.11.5`)
- **Android SDK** (for Android builds) or **macOS + Xcode + CocoaPods** (for iOS builds — see [docs/ios.md](docs/ios.md))

### Setup & Run

```bash
# 1. Clone the repository
git clone https://github.com/Poul0s/car_manager.git
cd car_manager

# 2. Install dependencies
flutter pub get

# 3. (Optional) Regenerate Drift database code after schema edits
dart run build_runner build

# 4. Run tests & static analysis
flutter test
flutter analyze

# 5. Launch on a connected device or emulator
flutter run
```

### Building a Release

```bash
# Android APK (configure android/key.properties for release signing)
flutter build apk --release

# Interactive version bump + Android release APK via Makefile
make release

# iOS IPA (macOS / Xcode required)
make ios_release
```

### Additional Documentation

- **Google Drive Backup Setup (OAuth & SHA-1):** [docs/sauvegarde_google_drive.md](docs/sauvegarde_google_drive.md)
- **iOS Build & Platform Differences:** [docs/ios.md](docs/ios.md)
- **Legal Documents (Privacy Policy, Terms, Legal Notice):** [docs/legal/](docs/legal)
- **Store Publication Guide (France / EU):** [docs/publication_store.md](docs/publication_store.md)

---

## License

The source code of this project is published under the **[PolyForm Noncommercial 1.0.0](LICENSE)** license:

- The source code is **source-available and free to use, copy, and modify for any non-commercial purpose** (personal use, study, hobby projects, research, non-profits, educational institutions, etc.).
- **Any commercial use is prohibited without prior written agreement** — including selling or distributing for a fee, publishing a modified version on an app store, integrating into a commercial product/service, or using the source code within a commercial activity. For commercial licensing inquiries, contact <paul@psalame.fr>.
- This is a **source-available** license (not an OSI-approved open-source license). The software is provided *"as is"*, without warranty of any kind.
- These terms govern the **source code**. Distributed store builds of the application are governed by the app's own [Terms of Use](docs/legal/conditions_utilisation.md), which allow normal usage including professional use (e.g., tracking vehicles for a carpooling activity).
- Third-party Flutter/Dart dependencies remain under their respective licenses (BSD, MIT, Apache 2.0, MPL 2.0).
- The application icon (`assets/icon/`) was AI-generated and is **not** covered by this license.

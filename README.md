# BluePixelsSolutions Mobile Application

BluePixelsSolutions is a professional property management mobile app built with Flutter. It delivers a premium SaaS-style experience for managing Properties, Units, Tenants, Rent collection, Maintenance, Messaging, and Accounting — with clean UI, responsive layouts, and real-time integrations.

## Table of Contents
- Overview
- Features
- Screenshots (placeholder)
- Quick Start
- Configuration
- Architecture
- Folder Structure
- Development
- Testing & Lint
- CI/CD (optional)
- Troubleshooting
- License

## Overview
- Purpose: Enable property managers to monitor portfolio KPIs, manage properties and units, track maintenance, process rent, and communicate with tenants.
- Platforms: Android, iOS, Web (experimental)
- Tech: Flutter, Material Design, REST APIs

## Features
- Dashboard with KPIs (Occupancy, Rent Collection, Maintenance Summary, Activity Feed)
- Properties screen showing real-time availability (Booked vs Available) from Sales Reservations
- Tenants list and details
- Maintenance work orders with statuses and priorities
- Messaging inbox and compose
- Accounting ledger view
- Static bottom navigation across main tabs (Dashboard, Properties, Tenants, Maintenance, Profile)

## Screenshots
> Add screenshots here once available (Dashboard, Properties, Tenants, Maintenance).

## Quick Start
Prerequisites:
- Flutter SDK installed
- Android/iOS tooling configured (Android Studio/Xcode)

Install & run:
```bash
flutter pub get
flutter run -d <device_id>
```

Web (optional):
```bash
flutter config --enable-web
flutter run -d chrome
```

## Configuration
- Base URL: Set in API clients (e.g. `blue_pixels_solutions/lib/src/core/network/api_client.dart` and feature APIs under `data/`).
- Auth Token: Stored and retrieved via `AppStorage`. Ensure login flow saves token before hitting protected endpoints.
- Availability Endpoint: Properties availability uses a server-side aggregated route:
  - `GET /api/Properties/availability?companyId={id}&reservationStatus=Active`
  - Returns: `propertyId, propertyName, totalUnits, bookedUnits` (client computes `availableUnits`).

## Architecture
- Feature-first modular structure: properties, tenants, maintenance, messaging, accounting
- Clean separation:
  - `domain/` models and interfaces
  - `data/` API repositories
  - `presentation/` pages/widgets
- UI components in `ui/widgets` and styling in `ui/styles`
- Static bottom navigation implemented via `IndexedStack` in Dashboard

## Folder Structure
- `blue_pixels_solutions/`
  - `lib/src/features/...` feature modules (properties, tenants, maintenance, etc.)
  - `lib/src/ui/...` reusable widgets and styles
- `templates/` demo app and examples (Firebase template, sample pages)

## Development
Run analyzer:
```bash
flutter analyze
```

Format:
```bash
flutter format .
```

Run on Android:
```bash
flutter run -d <android_device_id>
```

## Testing & Lint
- Unit/widget tests can be added under `test/`
- Use `flutter test` to run tests
- Analyzer is used for lint; CI can run `flutter analyze` in pull requests

## CI/CD (optional)
You can add GitHub Actions to run:
```yaml
name: Flutter CI
on: [push, pull_request]
jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
```

## Troubleshooting
- Infinite loader on details: ensure backend endpoint is reachable; the screen now shows error or fallback.
- Availability empty: verify `reservationStatus=Active` route and data; periodic polling refreshes every 20s.
- Android build failures: check SDK tools, accept licenses, and run `flutter doctor`.

## License
Copyright © BluePixelsSolutions. All rights reserved. Add your license statement or OSS license here (e.g., MIT) if applicable.

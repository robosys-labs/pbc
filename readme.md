# PayByChance Platform

This workspace is now a monorepo for the PayByChance platform plan.

## Current Focus

Phase 1 is a Flutter customer app demo with mock data. It demonstrates the
confidence-first user journey from illustrated onboarding through live cycles,
QR merchant entry, tickets, wallet ledger, winner proof, animated verification,
rich empty states, and transparent purchase status.

## Structure

- `mobile_customer/` - Flutter customer app demo.
- `mobile_customer/assets/illustrations/` - Brand SVG illustrations for
  onboarding, home, scan, and empty states.
- `backend/` - Laravel platform scaffold for the API/admin foundation.
- `RFP-PayByChance-Customer-Mobile-Application (1).pdf` - source RFP.

## Run The Flutter Demo

```powershell
cd mobile_customer
flutter pub get
flutter run
```

## Verify

```powershell
cd mobile_customer
flutter analyze
flutter test
```

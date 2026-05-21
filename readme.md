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

## Play Store Release

The Android Play Store pipeline lives in `.github/workflows/playstore-release.yml`.
It builds a signed AAB, can upload to the selected Play track, and can optionally
publish the Fastlane store listing assets.

Release notes and required secrets are documented in
`mobile_customer/PLAY_STORE_RELEASE.md`. Store graphics are generated with:

```powershell
cd mobile_customer
python tooling/generate_play_store_assets.py
```

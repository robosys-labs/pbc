# PayByChance Customer App

Flutter demo for the PayByChance customer journey: onboarding, first wallet
funding, ticket purchase, draw proof, notifications, wallet trail, and reward
claiming.

## Run

```powershell
flutter pub get
flutter run
```

## Verify

```powershell
flutter analyze
flutter test
flutter build appbundle --release
```

## Play Store

See `PLAY_STORE_RELEASE.md` for the Android release workflow, required GitHub
secrets, local credential paths, and Fastlane commands.

Generate Play Store graphics and marketing assets with:

```powershell
python tooling/generate_play_store_assets.py
```

# PayByChance Android Play Store Release

This project publishes the Android customer app as an Android App Bundle using Fastlane supply.

## Local Files That Stay Out Of Git

The repo ignores these release files:

- `android/key.properties`
- `android/app/upload-keystore.jks`
- `android/credentials/google-play-service.json`

For local release testing, place the Play service account JSON at:

```powershell
mobile_customer\android\credentials\google-play-service.json
```

The matching signing file is:

```properties
storeFile=upload-keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=paybychance
keyPassword=YOUR_KEY_PASSWORD
```

Put the keystore itself at:

```powershell
mobile_customer\android\app\upload-keystore.jks
```

## GitHub Secrets

Set these repository secrets before running the `Android Play Store Release` workflow:

- `ANDROID_UPLOAD_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON_B64`

You can use `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` instead of the base64 secret if preferred.

PowerShell helper for base64 secrets:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\upload-keystore.jks")) | Set-Clipboard
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\google-play-service.json")) | Set-Clipboard
```

## Local Build And Upload

```powershell
cd mobile_customer
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release --build-name 1.0.0 --build-number 260521001

cd android
fastlane upload_to_play track:internal release_status:draft aab:../build/app/outputs/bundle/release/app-release.aab
```

Set `PLAY_UPLOAD_STORE_LISTING=true` to upload the Fastlane metadata and Play Store graphics.

If Google Play rejects the first API upload for a newly created app, upload the
first AAB manually once in Play Console, then rerun the workflow. Fastlane supply
can then manage later uploads through the Play Developer API.

## Store Graphics

Generate the feature graphic, icon, screenshots, and reusable marketing graphics with:

```powershell
cd mobile_customer
python tooling/generate_play_store_assets.py
```

The script writes upload-ready files to `store_assets/` and mirrors Play Console assets into `android/fastlane/metadata/android/en-US/images/`.

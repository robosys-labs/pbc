# PayByChance Store Assets

Generated assets are stored here so the Play listing can be reviewed before upload.

## Play Store

- `play/feature_graphic.png`: `1024x500`, 24-bit PNG, no alpha.
- `play/icon.png`: `512x512`, PNG app icon for Play Console.
- `play/phone_screenshots/*.png`: `1080x1920`, 24-bit PNG, no alpha.

Fastlane mirrors these files under:

```text
android/fastlane/metadata/android/en-US/images/
```

## Marketing

- `marketing/launch_banner_1600x900.png`
- `marketing/social_square_1080.png`

Regenerate everything from the project root with:

```powershell
cd mobile_customer
python tooling/generate_play_store_assets.py
```

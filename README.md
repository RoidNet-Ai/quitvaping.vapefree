# Quit Vaping: Vape Free Tracker

Offline-first quit vaping tracker for Android and iOS (Flutter), in English and Arabic (RTL).

- **Package:** `com.roidnet.quitvaping.vapefree`
- **Features:** live vape-free timer, money / puffs / nicotine avoided, Craving SOS (box breathing + 5 min countdown), health milestones, journal, 7-day craving chart, triggers, 10 badges, slip handling that keeps the best streak, EN/AR, light/dark
- **Data:** local (`shared_preferences`), no account; pubspec lists Firebase packages, so declare data practices in the Play Data Safety form
- **Hooks (not wired):** `AdConfig` (AdMob), `IAPConfig` (subscriptions), Firebase setup workflow
- **Store assets:** `store/` (EN + AR listing text, 5 frames per language, feature graphics)

Health content is general information and not medical advice.

## CI

- `ci.yml`: analyze, tests, signed-with-debug release build (on push to main)
- `android_release.yml`: manual signed release (needs the repo secrets `KEYSTORE_*` and `TELEGRAM_*`)
- `screenshots.yml`: manual golden screenshots

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).

# Health declaration — quitvaping.vapefree (accurate to code, 2026-12-17)

What the app does: self-help quit-vaping tracker — vape-free timer,
money/puffs/nicotine-avoided estimates from user-entered usage, craving
SOS (breathing/countdown), general-information health milestones,
journal (cravings/moods/slips), taper allowance plan, lessons,
reminders, widget. Data is stored on-device (shared_preferences);
Firebase Analytics/Crashlytics only after UMP consent; AdMob ads;
RevenueCat purchases. No account, no HealthKit/Health Connect, no
sensors, no diagnosis, no treatment plan, no medication advice, no
clinician contact.

## Google Play — Health apps declaration (exact menu choices)
- Mental and behavioral health
  (Google definition includes addiction recovery programs — this app)
- Stress management, relaxation, mental acuity
  (guided breathing / craving-relaxation exercises)

Do NOT tick: Medical device apps (not regulated, not a device),
Diseases and conditions management, Clinical decision support,
Disease prevention and public health, Medication and treatment
management, Activity and fitness, Nutrition, Sleep, Period tracking,
Research studies. Category: Health & Fitness.

Play listing disclaimer (in every full description):
"This app is not a medical device and does not diagnose, treat, cure,
or prevent any medical condition."
In-app: Health page disclaimer + Settings > Medical notice, same meaning.

## Apple
- Category: Health & Fitness (primary), Lifestyle (secondary).
- Regulated medical device: No.
- App Privacy must match PrivacyInfo.xcprivacy: Tracking = Yes
  (Device ID, third-party advertising, ATT prompt, non-personalized
  ads if declined); Not linked: Purchase History (app functionality),
  Product Interaction (analytics), Crash Data + Performance Data
  (app functionality). Health/fitness data: not collected by us —
  quit/journal data stays on device and is never sent to our servers.
- Age rating: answer tobacco/nicotine references honestly (the app is
  about quitting vaping; it does not sell or promote vape products).

## Data Safety (Play) alignment
Collected/shared via SDKs only: Device or other IDs (ads/analytics),
App interactions (analytics), Crash logs + Diagnostics (Crashlytics),
Purchase history (RevenueCat/store). Encrypted in transit; users can
request deletion via support email; no account. Journal/health entries
are on-device only and not collected.

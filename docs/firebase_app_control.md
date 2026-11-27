# Firestore config/app_control (NOT created yet, needs the owner's approval)

The app reads `config/app_control` in Firebase project `roidnet-ai` (read only, via the Firestore client).
Nothing in the shared project has been created or changed. Add or merge this under the package key so other apps are not affected.
Firestore security rules must allow `read` on `config/app_control` for unauthenticated clients.

Suggested content (field `com_roidnet_quitvaping_vapefree` inside the shared document):

```json
{
  "com_roidnet_quitvaping_vapefree": {
    "latest_version": "1.1.0",
    "min_version": "",
    "force_update": false,
    "update_title_en": "Update available",
    "update_msg_en": "A new version is available with improvements. Please update.",
    "update_title_ar": "تحديث جديد متوفر",
    "update_msg_ar": "يتوفر إصدار جديد مع تحسينات. يرجى التحديث.",
    "store_url_android": "https://play.google.com/store/apps/details?id=com.roidnet.quitvaping.vapefree"
  }
}
```

Rules in the app: `force_update` false always shows a "Later" button, even if `min_version` is set. `min_version` empty means no forced update. Android with `force_update: true` uses the Play immediate in-app update, with a dialog as fallback. iOS needs `store_url_ios` after the App Store record exists.

#!/usr/bin/env bash
# Fetches android/app/google-services.json from the Firebase Management API.
# Needs env FIREBASE_SA_JSON (service account key). Never prints the key or the file.
set -euo pipefail
PROJECT="${FIREBASE_PROJECT:-roidnet-ai}"
PKG="${ANDROID_PACKAGE:-com.roidnet.quitvaping.vapefree}"
: "${FIREBASE_SA_JSON:?FIREBASE_SA_JSON secret is missing}"
KEY="$(mktemp)"
echo "step1"
trap 'rm -f "$KEY"' EXIT
echo "step2"
printf '%s' "$FIREBASE_SA_JSON" > "$KEY"
echo "step3"
if ! jq -e . "$KEY" >/dev/null 2>&1; then
  # The secret may be stored base64 encoded.
  printf '%s' "$FIREBASE_SA_JSON" | base64 -d > "$KEY" 2>/dev/null || true
  jq -e .type "$KEY" >/dev/null 2>&1 || { echo "FIREBASE_SA_JSON is not valid JSON or base64 JSON"; exit 1; }
fi
echo "step4"
gcloud auth activate-service-account --key-file="$KEY" >/dev/null || { echo "gcloud auth failed"; exit 1; }
echo "step5"
TOKEN=$(gcloud auth print-access-token --scopes=https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/firebase 2>/tmp/gc.err || gcloud auth print-access-token 2>>/tmp/gc.err || true)
echo "step6"
[ -n "$TOKEN" ] || { echo "no access token:"; sed 's/[A-Za-z0-9_-]\{40,\}/<redacted>/g' /tmp/gc.err | head -5; exit 1; }
echo "::add-mask::$TOKEN"
API=https://firebase.googleapis.com/v1beta1
code=$(curl -s -o /tmp/apps.json -w '%{http_code}' -H "Authorization: Bearer $TOKEN" "$API/projects/$PROJECT/androidApps")
echo "step7"
[ "$code" = 200 ] || { echo "androidApps HTTP $code"; head -c 300 /tmp/apps.json; exit 1; }
APP=$(jq -r --arg p "$PKG" '[.apps[]? | select(.packageName==$p) | .appId][0] // empty' /tmp/apps.json)
echo "step8"
[ -n "$APP" ] || { echo "Android app $PKG is not registered in Firebase project $PROJECT"; exit 1; }
code=$(curl -s -o /tmp/cfg.json -w '%{http_code}' -H "Authorization: Bearer $TOKEN" "$API/projects/$PROJECT/androidApps/$APP/config")
echo "step9"
[ "$code" = 200 ] || { echo "config HTTP $code"; exit 1; }
jq -r '.configFileContents' /tmp/cfg.json | base64 -d > android/app/google-services.json
rm -f /tmp/cfg.json
jq -e --arg p "$PKG" '.client[0].client_info.android_client_info.package_name == $p' android/app/google-services.json >/dev/null
echo "google-services.json written for $PKG (project $PROJECT)"

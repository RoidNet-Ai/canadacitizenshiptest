#!/usr/bin/env bash
# Registers this app's Android and iOS apps in the shared Firebase project
# (idempotent). Needs env FIREBASE_SA_JSON. Never prints the key or any config.
# Does not touch Firestore or any shared data.
set -euo pipefail
PROJECT="${FIREBASE_PROJECT:-roidnet-ai}"
PKG="${ANDROID_PACKAGE:-com.roidnet.canadacitizenshiptest}"
BUNDLE="${IOS_BUNDLE:-$PKG}"
NAME="${APP_DISPLAY_NAME:-Canadian Citizenship Test Prep}"
: "${FIREBASE_SA_JSON:?FIREBASE_SA_JSON secret is missing}"
KEY="$(mktemp)"
trap 'rm -f "$KEY"' EXIT
printf '%s' "$FIREBASE_SA_JSON" > "$KEY"
gcloud auth activate-service-account --key-file="$KEY" >/dev/null 2>&1
TOKEN=$(gcloud auth print-access-token)
echo "::add-mask::$TOKEN"
API=https://firebase.googleapis.com/v1beta1

register() { # kind listKey idField id body
  local kind="$1" idField="$2" id="$3" body="$4"
  local found
  found=$(curl -fsS -H "Authorization: Bearer $TOKEN" "$API/projects/$PROJECT/$kind" \
    | jq -r --arg f "$idField" --arg v "$id" '[.apps[]? | select(.[$f]==$v) | .appId][0] // empty')
  if [ -n "$found" ]; then echo "$kind: $id already registered ($found)"; return; fi
  local op
  op=$(curl -fsS -X POST -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d "$body" "$API/projects/$PROJECT/$kind" | jq -r '.name')
  for _ in $(seq 1 30); do
    local done
    done=$(curl -fsS -H "Authorization: Bearer $TOKEN" "$API/$op" | jq -r '.done // false')
    [ "$done" = "true" ] && { echo "$kind: $id registered"; return; }
    sleep 3
  done
  echo "$kind: timed out waiting for $id"; exit 1
}

register androidApps packageName "$PKG" "$(jq -nc --arg p "$PKG" --arg n "$NAME" '{packageName:$p,displayName:$n}')"
register iosApps bundleId "$BUNDLE" "$(jq -nc --arg p "$BUNDLE" --arg n "$NAME" '{bundleId:$p,displayName:$n}')"

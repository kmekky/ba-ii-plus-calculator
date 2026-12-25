#!/usr/bin/env bash
# Builds the signed APK without Gradle: aapt2 -> javac/ecj -> d8 -> zip -> zipalign -> apksigner.
# Needs an Android SDK (build-tools 34 + platform 34) and a JDK (javac, or ecj.jar with a JRE).
# Signing: set APK_KEYSTORE (path), APK_KS_PASS, APK_KEY_PASS. Without a keystore the APK is left unsigned.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/workspace/sdk}}"
BT="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -1 || true)"
[ -z "$BT" ] && BT="$(ls -d "$SDK"/android-14 2>/dev/null | head -1 || true)"
AJ="$(ls "$SDK"/platforms/android-34/android.jar 2>/dev/null || echo "$SDK/android-34/android.jar")"
[ -x "$BT/aapt2" ] || { echo "no aapt2 under $BT"; exit 1; }
[ -f "$AJ" ] || { echo "no android.jar at $AJ"; exit 1; }
WORK="$ROOT/build"; OUT="$ROOT/apk/out"
rm -rf "$WORK"; mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex" "$WORK/stage/assets" "$OUT"

echo "== assets"
cp "$ROOT/index.html" "$ROOT/manifest.json" "$ROOT/baiiplus-guidebook.pdf" "$ROOT/icon-192.png" "$ROOT/icon-512.png" "$WORK/stage/assets/"
cp -r "$ROOT/ocr" "$WORK/stage/assets/ocr"

echo "== resources"
"$BT/aapt2" compile --dir "$ROOT/apk/res" -o "$WORK/res.zip"
"$BT/aapt2" link -o "$WORK/base.apk" -I "$AJ" --manifest "$ROOT/apk/AndroidManifest.xml" \
  -R "$WORK/res.zip" --java "$WORK/gen" --auto-add-overlay --min-sdk-version 24 --target-sdk-version 34

echo "== java"
find "$ROOT/apk/java" "$WORK/gen" -name '*.java' > "$WORK/sources.txt"
if command -v javac >/dev/null 2>&1; then
  javac -nowarn -source 8 -target 8 -bootclasspath "$AJ" -d "$WORK/classes" @"$WORK/sources.txt"
else
  java -jar "${ECJ_JAR:-$ROOT/ecj.jar}" -source 8 -target 8 -nowarn -bootclasspath "$AJ" -d "$WORK/classes" @"$WORK/sources.txt"
fi

echo "== dex"
find "$WORK/classes" -name '*.class' > "$WORK/classes.txt"
"$BT/d8" --min-api 24 --lib "$AJ" --output "$WORK/dex" @"$WORK/classes.txt"
cp "$WORK/dex/classes.dex" "$WORK/stage/"
( cd "$WORK/stage" && zip -q -X -r "$WORK/base.apk" classes.dex assets )

echo "== align + sign"
"$BT/zipalign" -f 4 "$WORK/base.apk" "$WORK/aligned.apk"
KS="${APK_KEYSTORE:-$ROOT/apk/ba2plus-release.jks}"
if [ -f "$KS" ]; then
  "$BT/apksigner" sign --ks "$KS" --ks-pass "pass:${APK_KS_PASS:?}" --key-pass "pass:${APK_KEY_PASS:?}" \
    --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
    --out "$OUT/BA2Plus-Karim.apk" "$WORK/aligned.apk"
  "$BT/apksigner" verify --print-certs "$OUT/BA2Plus-Karim.apk"
else
  echo "!! no keystore at $KS - leaving the APK unsigned"
  cp "$WORK/aligned.apk" "$OUT/BA2Plus-Karim.apk"
fi
ls -l "$OUT"

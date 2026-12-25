# BA II Plus — حاسبة مالية / Financial calculator

A working replica of the Texas Instruments BA II Plus for the browser and for Android,
built for study (DBA, Corporate Finance). Mobile first, Arabic, English and French.

## What it does

- The full 44-key layout with the 2ND layer: CPT, ENTER, arrows, ON/OFF, TVM keys,
  cash flows, bonds, depreciation, statistics, dates, interest conversion, percent
  change, profit margin, breakeven, memories, and the format settings.
- Worksheets behave like the calculator: ENTER stores, CPT computes, arrows move,
  2ND SET switches a setting, 2ND CLR WORK clears the worksheet.
- Key guide, guided practice, 36 exercises with worked solutions, the official TI
  guidebook inside, and the standard and Professional skins.
- **Solve from a photo** (v1.6): the photo key on the device (or the "From photo" tab)
  takes a picture or opens an image, reads the problem **on the device** with the
  bundled OCR engine (`ocr/`, tesseract.js), pulls out N, I/Y, PV, PMT, FV and P/Y,
  shows them as editable fields, then solves with this app's own engine and shows the
  steps. "Load the values" puts the registers into the calculator. Nothing is uploaded
  and no service or key is involved; the calculator keeps working offline without it.

## Files

- `index.html` — the whole app (engine, calculator, guide, practice, photo panel).
- `ocr/` — the offline text reader: tesseract.js, its worker, the wasm core and the
  English model (about 6 MB). Loaded only when the photo panel is used.
- `apk/` — the Android wrapper: manifest, `MainActivity` (WebView, camera capture
  through `onShowFileChooser`, PDF hand-off) and `AssetProvider`.
- `build-apk.sh` — builds and signs the APK without Gradle (aapt2 → javac/ecj → d8 →
  zipalign → apksigner).
- `manifest.json`, `sw.js` — PWA install and offline cache.

## Building the APK

    ANDROID_HOME=/path/to/android-sdk \
    APK_KEYSTORE=/path/to/ba2plus-release.jks \
    APK_KS_PASS=... APK_KEY_PASS=... \
    bash build-apk.sh

Needs build-tools 34 and platform 34. Signing key is **not** in this repository: every
release must use the same keystore (`CN=Karim Mekky`, SHA-256
`c540bc41…d45e`) or Android will refuse the update. Without a keystore the script
leaves the APK unsigned.

## Accuracy

The calculation engine is checked against published values from the TI BA II Plus
guidebook and independent references.

Built for Karim Mekky.

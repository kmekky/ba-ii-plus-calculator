#!/usr/bin/env bash
# Builds a self-contained offline APK of the calculator (WebView + bundled assets).
# Runs inside GitHub Actions; writes the APK to apk/out/BA2Plus-Karim.apk
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
PROJ="apk/android"
rm -rf "$PROJ"
mkdir -p "$PROJ/app/src/main/java/com/kmekky/baiiplus" \
         "$PROJ/app/src/main/assets" \
         "$PROJ/app/src/main/res/drawable" \
         "$PROJ/app/src/main/res/xml" \
         "$PROJ/app/src/main/res/values"

cp index.html manifest.json baiiplus-guidebook.pdf icon-192.png icon-512.png "$PROJ/app/src/main/assets/"
cp icon-192.png "$PROJ/app/src/main/res/drawable/ic_launcher.png"

cat > "$PROJ/settings.gradle" <<'EOF'
rootProject.name = "BA2Plus"
include ':app'
EOF

cat > "$PROJ/build.gradle" <<'EOF'
buildscript {
  repositories { google(); mavenCentral() }
  dependencies { classpath 'com.android.tools.build:gradle:8.5.2' }
}
allprojects { repositories { google(); mavenCentral() } }
EOF

cat > "$PROJ/gradle.properties" <<'EOF'
org.gradle.jvmargs=-Xmx2048m
android.useAndroidX=true
EOF

cat > "$PROJ/app/build.gradle" <<'EOF'
apply plugin: 'com.android.application'
android {
  namespace 'com.kmekky.baiiplus'
  compileSdk 34
  defaultConfig {
    applicationId 'com.kmekky.baiiplus'
    minSdk 24
    targetSdk 34
    versionCode 1
    versionName '1.0'
  }
  compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
  }
  buildTypes {
    debug { }
    release { minifyEnabled false }
  }
  lint { abortOnError false }
}
dependencies {
  implementation 'androidx.core:core:1.13.1'
}
EOF

cat > "$PROJ/app/src/main/res/values/strings.xml" <<'EOF'
<resources>
  <string name="app_name">BA II Plus</string>
</resources>
EOF

cat > "$PROJ/app/src/main/res/xml/file_paths.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths>
  <cache-path name="cache" path="." />
  <files-path name="files" path="." />
</paths>
EOF

cat > "$PROJ/app/src/main/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <application
      android:label="@string/app_name"
      android:icon="@drawable/ic_launcher"
      android:allowBackup="true"
      android:supportsRtl="true"
      android:theme="@android:style/Theme.NoTitleBar">
    <activity
        android:name=".MainActivity"
        android:exported="true"
        android:configChanges="orientation|screenSize|keyboardHidden"
        android:windowSoftInputMode="adjustResize">
      <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
      </intent-filter>
    </activity>
    <provider
        android:name="androidx.core.content.FileProvider"
        android:authorities="${applicationId}.fileprovider"
        android:exported="false"
        android:grantUriPermissions="true">
      <meta-data
          android:name="android.support.FILE_PROVIDER_PATHS"
          android:resource="@xml/file_paths" />
    </provider>
  </application>
</manifest>
EOF

cat > "$PROJ/app/src/main/java/com/kmekky/baiiplus/MainActivity.java" <<'EOF'
package com.kmekky.baiiplus;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import androidx.core.content.FileProvider;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;

public class MainActivity extends android.app.Activity {
    private WebView web;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        web = new WebView(this);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        s.setDatabaseEnabled(true);
        s.setSupportZoom(false);
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                String url = request.getUrl().toString();
                if (url.endsWith(".pdf")) {
                    openPdf(url);
                    return true;
                }
                if (url.startsWith("file://")) return false;
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
                } catch (Exception ignored) { }
                return true;
            }
        });
        setContentView(web);
        web.loadUrl("file:///android_asset/index.html");
    }

    private void openPdf(String assetUrl) {
        try {
            String name = assetUrl.substring(assetUrl.lastIndexOf('/') + 1);
            InputStream in = getAssets().open(name);
            File out = new File(getCacheDir(), name);
            FileOutputStream fos = new FileOutputStream(out);
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) fos.write(buf, 0, n);
            fos.close();
            in.close();
            Uri uri = FileProvider.getUriForFile(this, getPackageName() + ".fileprovider", out);
            Intent i = new Intent(Intent.ACTION_VIEW);
            i.setDataAndType(uri, "application/pdf");
            i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(Intent.createChooser(i, "Open guidebook"));
        } catch (Exception e) {
            web.loadUrl("javascript:alert('No PDF viewer app found')");
        }
    }

    @Override
    public void onBackPressed() {
        if (web != null && web.canGoBack()) web.goBack();
        else super.onBackPressed();
    }
}
EOF

cd "$PROJ"
gradle --no-daemon assembleDebug
mkdir -p "$ROOT/apk/out"
cp app/build/outputs/apk/debug/app-debug.apk "$ROOT/apk/out/BA2Plus-Karim.apk"
ls -l "$ROOT/apk/out/"

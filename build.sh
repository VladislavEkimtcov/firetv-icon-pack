#!/usr/bin/env bash
# Builds build/firetv-icons.apk with Android SDK CLI tools.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

MIN_SDK=25
VERSION_CODE=3
VERSION_NAME=1.2.0

SDK=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
if [[ -z $SDK ]]; then
  for d in /opt/homebrew/share/android-commandlinetools "$HOME/Library/Android/sdk"; do
    if [[ -f $d/platforms/android-$MIN_SDK/android.jar ]]; then SDK=$d; break; fi
  done
fi
[[ -n $SDK ]] || { echo "error: Android SDK not found. Set ANDROID_HOME or ANDROID_SDK_ROOT." >&2; exit 1; }

JAR=$SDK/platforms/android-$MIN_SDK/android.jar
BT=$(find "$SDK/build-tools" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V | tail -1 || true)
[[ -f $JAR ]] || { echo "error: $JAR missing — sdkmanager 'platforms;android-$MIN_SDK'" >&2; exit 1; }
[[ -x $BT/aapt2 ]] || { echo "error: no build-tools in $SDK — sdkmanager 'build-tools;34.0.0'" >&2; exit 1; }

if [[ -z ${JAVA_HOME:-} || ! -x ${JAVA_HOME:-}/bin/javac ]]; then
  for j in /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home /usr/lib/jvm/java-17-openjdk \
           "$(/usr/libexec/java_home -v 17 2>/dev/null || true)"; do
    if [[ -n $j && -x $j/bin/javac ]]; then JAVA_HOME=$j; break; fi
  done
fi
[[ -x ${JAVA_HOME:-}/bin/javac ]] || { echo "error: JDK 17 required — brew install openjdk@17" >&2; exit 1; }
export JAVA_HOME

KEYSTORE=${KEYSTORE:-$PWD/release.keystore}
KEYPASS=${KEYPASS:-firetvicons}
if [[ ! -f $KEYSTORE ]]; then
  echo "Generating release keystore at $KEYSTORE..."
  keytool -genkeypair -keystore "$KEYSTORE" -storepass "$KEYPASS" -keypass "$KEYPASS" \
    -alias firetvicons -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Fire TV Icons, O=FireTvIcons, C=US"
fi

rm -rf build
mkdir -p build/compiled build/classes

echo "Compiling resources..."
"$BT/aapt2" compile --dir res -o build/compiled/

echo "Linking APK..."
"$BT/aapt2" link \
  -I "$JAR" \
  --manifest AndroidManifest.xml \
  -A assets \
  --min-sdk-version $MIN_SDK \
  --target-sdk-version 34 \
  --version-code $VERSION_CODE \
  --version-name "$VERSION_NAME" \
  --java build/src \
  -o build/app.unsigned.apk \
  build/compiled/*.flat

echo "Compiling Java classes..."
"$JAVA_HOME/bin/javac" \
  --release 8 \
  -cp "$JAR" \
  -d build/classes \
  $(find src build/src -name "*.java")

echo "Generating DEX bytecode..."
"$BT/d8" \
  --min-api $MIN_SDK \
  --output build/ \
  $(find build/classes -name "*.class")

cd build
"$JAVA_HOME/bin/jar" uf app.unsigned.apk classes.dex
cd ..

echo "Aligning APK..."
"$BT/zipalign" -f 4 build/app.unsigned.apk build/firetv-icons.apk

echo "Signing APK..."
"$BT/apksigner" sign \
  --ks "$KEYSTORE" \
  --ks-pass "pass:$KEYPASS" \
  --key-pass "pass:$KEYPASS" \
  --ks-key-alias firetvicons \
  build/firetv-icons.apk

echo "Verifying signature..."
"$BT/apksigner" verify -v build/firetv-icons.apk

SIZE=$(wc -c < build/firetv-icons.apk | tr -d ' ')
echo "built build/firetv-icons.apk ($SIZE bytes)"

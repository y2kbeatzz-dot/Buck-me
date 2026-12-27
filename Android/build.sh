#!/bin/bash
set -eu
cd "$(dirname "$0")"
B="${BUILD_TOOLS:-$ANDROID_HOME/build-tools/35.0.0}"
A="${ANDROID_JAR:-$ANDROID_HOME/platforms/android-35/android.jar}"
mkdir -p out/{classes,dex,gen}
"$B/aapt2" compile --no-crunch --dir res -o out/res.zip
"$B/aapt2" link -I "$A" --manifest AndroidManifest.xml --java out/gen -o out/base.apk out/res.zip
[ -f out/qr.jar ] || curl -fsSL https://repo.maven.apache.org/maven2/com/google/zxing/core/3.5.3/core-3.5.3.jar -o out/qr.jar
if [ -n "${ECJ:-}" ]; then compiler=(java -jar "$ECJ" -1.8 -nowarn); else compiler=(javac -source 8 -target 8); fi
"${compiler[@]}" -encoding UTF-8 -cp "$A:out/qr.jar" -d out/classes MainActivity.java out/gen/com/ksyusha/buckme/R.java
"$B/d8" --min-api 26 --lib "$A" --output out/dex $(find out/classes -name '*.class') out/qr.jar
cd out
zip -qj base.apk dex/classes.dex
"$B/zipalign" -f 4 base.apk aligned.apk
[ -f debug.jks ] || keytool -genkeypair -keystore debug.jks -storepass android -keypass android -alias buck -keyalg RSA -validity 3650 -dname CN=BuckMe
"$B/apksigner" sign --ks debug.jks --ks-pass pass:android --out BuckMe.apk aligned.apk
"$B/apksigner" verify --verbose BuckMe.apk

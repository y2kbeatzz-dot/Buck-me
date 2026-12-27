#!/bin/bash
set -eu
cd "$(dirname "$0")"
B="${BUILD_TOOLS:-$ANDROID_HOME/build-tools/35.0.0}"
A="${ANDROID_JAR:-$ANDROID_HOME/platforms/android-35/android.jar}"
mkdir -p out/{classes,dex,res/drawable-nodpi}
cp ../Android/res/drawable-nodpi/mark.png out/res/drawable-nodpi/
"$B/aapt2" compile --dir out/res -o out/res.zip
"$B/aapt2" link -I "$A" --manifest AndroidManifest.xml -o out/watch.apk out/res.zip
if [ -n "${ECJ:-}" ]; then compiler=(java -jar "$ECJ" -1.8 -nowarn); else compiler=(javac -source 8 -target 8); fi
"${compiler[@]}" -cp "$A:../Android/out/qr.jar" -d out/classes Watch.java
"$B/d8" --min-api 28 --lib "$A" --output out/dex $(find out/classes -name '*.class') ../Android/out/qr.jar
zip -qj out/watch.apk out/dex/classes.dex
"$B/zipalign" -f 4 out/watch.apk out/aligned.apk
"$B/apksigner" sign --ks ../Android/out/debug.jks --ks-pass pass:android --out out/BuckMe-Wear.apk out/aligned.apk
"$B/apksigner" verify out/BuckMe-Wear.apk

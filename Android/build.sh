#!/bin/bash
set -eu
cd "$(dirname "$0")"
B="${BUILD_TOOLS:-$ANDROID_HOME/build-tools/35.0.0}"
A="${ANDROID_JAR:-$ANDROID_HOME/platforms/android-35/android.jar}"
mkdir -p out/{classes,dex,gen}
mkdir -p out/{assets,lib}
test -s ../NativeWeb/WorldWallet/index.html || { echo "Build embedded wallet: cd web-wallet && npm ci && npm run native"; exit 1; }
mkdir -p out/assets/world-wallet
cp ../NativeWeb/WorldWallet/index.html out/assets/world-wallet/index.html
[ -f out/tess.aar ] || curl -fsSL --retry 3 https://repo.maven.apache.org/maven2/com/rmtheis/tess-two/9.1.0/tess-two-9.1.0.aar -o out/tess.aar || curl -fsSL --retry 5 https://repo1.maven.org/maven2/com/rmtheis/tess-two/9.1.0/tess-two-9.1.0.aar -o out/tess.aar
[ -f out/assets/eng.traineddata ] || curl -fsSL --retry 3 https://raw.githubusercontent.com/tesseract-ocr/tessdata/3.04.00/eng.traineddata -o out/assets/eng.traineddata || curl -fsSL --retry 5 https://cdn.jsdelivr.net/gh/tesseract-ocr/tessdata@3.04.00/eng.traineddata -o out/assets/eng.traineddata
echo '99f307367539699e3fddd09e0f27f24af14655c545b7b8ccea29277266c10ad8  out/tess.aar' | sha256sum -c
echo 'c0515c9f1e0c79e1069fcc05c2b2f6a6841fb5e1082d695db160333c1154f06d  out/assets/eng.traineddata' | sha256sum -c
unzip -qo out/tess.aar classes.jar 'jni/*' -d out
cp -R out/jni/* out/lib/
cp LICENSE-ZXing.txt out/assets/Apache-2.0.txt
echo "tess-two 9.1.0 and Tesseract OCR English data 3.04.00, Apache-2.0. ZXing 3.5.3, Apache-2.0." > out/assets/NOTICE.txt
"$B/aapt2" compile --no-crunch --dir res -o out/res.zip
"$B/aapt2" link -A out/assets -I "$A" --manifest AndroidManifest.xml --java out/gen -o out/base.apk out/res.zip
[ -f out/qr.jar ] || curl -fsSL --retry 3 https://repo.maven.apache.org/maven2/com/google/zxing/core/3.5.3/core-3.5.3.jar -o out/qr.jar || curl -fsSL --retry 5 https://repo1.maven.org/maven2/com/google/zxing/core/3.5.3/core-3.5.3.jar -o out/qr.jar
echo "8d8064c1636fdaef7189dd9055c7d59950a8940a12f2293956446ec3c109fd82  out/qr.jar" | sha256sum -c
if [ -n "${ECJ:-}" ]; then compiler=(java -jar "$ECJ" -1.8 -nowarn); else compiler=(javac -source 8 -target 8); fi
"${compiler[@]}" -encoding UTF-8 -cp "$A:out/qr.jar:out/classes.jar" -d out/classes *.java out/gen/com/ksyusha/buckme/R.java
"$B/d8" --min-api 26 --lib "$A" --output out/dex $(find out/classes -name '*.class') out/qr.jar out/classes.jar
cd out
zip -qr base.apk lib
zip -qj base.apk dex/classes.dex
"$B/zipalign" -f 4 base.apk aligned.apk
[ -f debug.jks ] || keytool -genkeypair -keystore debug.jks -storepass android -keypass android -alias buck -keyalg RSA -validity 3650 -dname CN=BuckMe
"$B/apksigner" sign --ks debug.jks --ks-pass pass:android --out BuckMe.apk aligned.apk
"$B/apksigner" verify --verbose BuckMe.apk

# Building and validating

See existing [BUILD.md](BUILD.md) for environment prerequisites. Generate original artwork from the repository root: Node 22, `npm install --no-save @napi-rs/canvas@1.2.1 && node art.cjs`. Includes new stickers.

Android: install JDK 17, Android SDK platform 35 and Build Tools 35.0.0, then `bash Android/build.sh`; test-signed APK is in Android/out. Run `bash Wear/build.sh` after Android for Wear OS. The scripts verify pinned ZXing/OCR downloads and test APK signatures. The local key is intentionally not committed. Signature mismatches may require uninstalling (loses data); save records first. No production signing is configured.

iOS: Mac with Xcode, XcodeGen and Node. `xcodegen generate`; build scheme BuckMe on a supported device or use the CI unsigned IPA. Sign app and embedded widget with your authorized signing team and compatible identifiers. Unsigned IPA is not directly installable. Watch: generate in Watch and build BuckWatch, then sign separately.

Run unit tests:
```sh
mkdir -p /tmp/buck-java-test
javac -d /tmp/buck-java-test Android/PaymentHandoff.java tests/PaymentHandoffTest.java
java -cp /tmp/buck-java-test com.ksyusha.buckme.PaymentHandoffTest
swiftc iPhone/PaymentHandoff.swift tests/swift/main.swift -o /tmp/buck-payment-test
/tmp/buck-payment-test
```

CI builds both phones independently on pushes or manual dispatch; successful phone artifacts upload before wearable stages. The workflows no longer cancel earlier iOS jobs. When a hosted macOS runner cannot be acquired, retry the failed job or manually dispatch the workflow with `platform: ios` and, if ARM capacity is constrained, `ios_runner: macos-15-intel`. The Intel runner is an alternate hosted runner, not a guarantee or a verified build until CI passes. Normal pushes and tags build both platforms on the default runner. Tagged releases require matching embedded version, semantic tag, main-history ancestry, both jobs successful and archive integrity. CI generates a **draft** with checksum manifest; maintainer must verify devices and publish. Never sign with credentials in the repository. Logs and artifacts are available via Actions and are not a substitute for device testing.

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

CI builds both phones independently on pushes or manual dispatch; successful phone artifacts upload before wearable stages. The workflows no longer cancel earlier iOS jobs. Repeated ARM allocation failures prompted switching the automatic iOS runner to GitHub's standard `macos-15-intel`. Normal pushes and tags still build both platforms and upload the same artifacts. The Intel image is a temporary mitigation for ARM pool capacity; it is not a different iPhone target or a guarantee. For an infrastructure-only retry, use 'Re-run failed jobs' on the new run, or manually dispatch `platform: ios` with `ios_runner: macos-15` to try the other hosted pool (when the updated dispatch inputs are available). Check runner status and the toolchain diagnostic step: if no runner was acquired, no app compilation took place. If both pools repeatedly fail, consult GitHub runner status/support, not app-code workarounds. Only use a trusted dedicated macOS build environment after security/permission review. Tagged releases require matching embedded version, semantic tag, main-history ancestry, both jobs successful and archive integrity. CI generates a **draft** with checksum manifest; maintainer must verify devices and publish. Never sign with credentials in the repository. Logs and artifacts are available via Actions and are not a substitute for device testing.

Both phone builds require the generated offline wallet: from the repository root run `npm ci --prefix web-wallet && npm run --prefix web-wallet native` before XcodeGen / Android build. CI verifies the generated resource is inside both final packages. Browser checks exercise the offline file with a mock native storage bridge; this is not a native device test.

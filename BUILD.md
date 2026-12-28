Generate the artwork with Node 22 or newer using `npm install --no-save @napi-rs/canvas@1.2.1 && node art.cjs`.

Android requires a JDK 17+, zip, curl, ANDROID_HOME, platform 35 and Build Tools 35.0.0. Run `bash Android/build.sh`. This makes a test APK using a local debug key in Android/out. Independent builds with new keys cannot update each other in place. Uninstalling removes local settings. ZXing Core 3.5.3 provides QR encoding under Apache 2.0.

On a Mac with Xcode and XcodeGen run `xcodegen generate` then open BuckMe.xcodeproj. Set your signing team before installing on iPhone. The CI IPA is unsigned and requires signing. See the Actions tab for build results.

Build Wear OS with bash Wear/build.sh after Android. Android/build.sh verifies the pinned English OCR model and tess-two archive. For watchOS run xcodegen generate from Watch and select the BuckWatch scheme. Sign the iOS app and its embedded BuckWidgets extension with compatible identifiers to retain widgets and Live Activities.

Before either phone build, generate the offline Seabright Wallet resource with `npm ci --prefix web-wallet && npm run --prefix web-wallet native`. It must exist at `NativeWeb/WorldWallet/index.html` before XcodeGen or Android packaging. For browser checks, run `cd web-wallet && npm ci && npm test && npm run native && npx playwright install chromium && node tests/browser-smoke.mjs && node tests/native-smoke.mjs`.

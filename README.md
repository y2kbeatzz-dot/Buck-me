# Buck Me
 
![Buck Me launcher icon](docs/icon.jpg)

[Download the current release](https://github.com/y2kbeatzz-dot/Buck-me/releases/latest)

![Twenty card backgrounds, without runtime text](docs/cards.jpg)

Independent native mobile companion by Ksyusha (Ксюша). Original artwork and interface. Unaffiliated with Rockstar Games or Cash App.

Android uses Java and iPhone uses SwiftUI. Drag a card to tilt, tap to reveal your payment QR, and switch between twenty local card slots. Each stores a nickname and optional last four only. Enter your own public Cashtag before sharing. Check the recipient and amount in Cash App before paying. Requests share a message. The savings goal is a personal tracker, and changing it never moves funds. Settings are local to the device.

No bank connection, card issuance, balance sync, payment confirmation or transaction processing. Never enter a full card number, PIN or security code.


## Version 2.2.0

Swipe between 20 designs. Drag for perspective, tap for a payment QR, or hold for inspection. Studio includes 16 accent palettes, personal artwork, privacy preferences, optional sensor tilt, and creator links. Tap the wordmark seven times for the signature design.

Activity provides editable manual entries, search, monthly category bars, budget tracking and report sharing. People includes local Cashtags and bill splitting. Money amounts are USD. Review the recipient in Cash App before paying. These are personal records, not verified statements. Device authentication gates the interface. The manual activity ledger uses AES-GCM with a Keychain or Android Keystore key. Preferences, savings, contacts and images are outside this extra encryption layer.

See [build instructions](BUILD.md). The APK is test-signed with a fresh local key on each CI run. Replacing it can require uninstalling the previous build and losing its local data. The IPA requires your own signing.

## Scope

This version does not include bank linking or card issuance, cloud accounts, shared sync, device transfers, verified receipts or hosted community services. No card PIN or full card number is needed.

Six local savings pots support named goals. Each tracks its own progress. The optional achievement score rewards profile setup, record keeping, budgeting and savings milestones. No money is transferred by these actions.

### Platform notes

Android uses system device credentials for optional app lock and supports screenshot blocking. iOS uses LocalAuthentication. Device tilt requires compatible sensors. The dashboard uses perspective effects. Studio renders an interactive 3D card with a foil shader. Theme presets adjust accent colors. Some collections share a layout in different colors. The preview above shows the artwork, not screenshots of the running app.

### New wallet

Checking is the net of all manual entries. Tap the piggy bank to edit your local savings, or the pot name to switch goals. Savings are tracked separately from Checking. Perks shows personal progress. Pay previews a USD amount and Cashtag. The handoff opens the Cash App profile, where you must enter the amount and verify the recipient. Wallet setup helps you use an eligible real card for contactless purchases. Buck Me does not accept taps or provision its designs into a payment wallet.

Choose a receipt photo in Activity and check the suggested values before saving. Studio schedules local reminders and shares BM1 codes for color, design and foil strength. Phone widgets launch shortcuts. On supported iPhones the optional Live Activity displays the selected savings percentage publicly on the Lock Screen. The standalone Wear OS app displays a payment QR. The Apple Watch app stores a Cashtag and calculates bill splits. The watch apps keep their own data.

These experimental packages have build checks only. Back up personal records manually before changing signatures or uninstalling. A shared activity report is plaintext and cannot restore the app.

## Development toward v3.0

See [project status](DEVELOPMENT_STATUS.md), [roadmap](ROADMAP.md), [contributor instructions](AGENTS.md), [payment integration limits](PAYMENT_INTEGRATION.md), and [credits](CONTRIBUTORS.md). The official website source is in `docs/`; Pages must be enabled by a maintainer after review. The published release remains the one linked above.

### Next development build: Buck World

An **optional, offline fictional game** reachable from Wallet or Studio. Explore Seabright City, claim daily virtual rewards, earn XP by completing each district's local job, unlock cosmetics and select personality modes. VB is not USD or a real balance and cannot be purchased, transferred, redeemed or withdrawn. Fictional progress is separate from all financial records and is resettable from the game. This does not connect to any provider or social server.

Emoji Studio adds 14 original designs and seven system emoji, favorites, recent reactions, search, a mature-gesture opt-in, shareable emoji and an animated cosmetic preview. Request notes can include emoji. iPhone startup has an optional skippable animation, and Android adds a brief wordmark entrance. Effects obey motion and power settings. These changes are under review in the development branch, not represented by the earlier alpha.1 download.

[Existing v3.0.0-alpha.1 development prerelease](https://github.com/y2kbeatzz-dot/Buck-me/releases/tag/v3.0.0-alpha.1) · [Development status](DEVELOPMENT_STATUS.md)

### Playable Seabright Wallet web demo

The separate [web-wallet](web-wallet/) project is an original local-only browser game. Run `cd web-wallet && npm ci && npm run dev`. It includes cash/checking/vault, four tiers, pending payouts, interactive city cashpoints, virtual co-owner requests, animated foil cards and sounds. VB is not money; no real accounts or payment cards. Web builds/tests run via the Buck World web wallet Actions workflow. Native Buck World Live Activity code is separate and needs an iOS 16.2+ device with Live Activities enabled.

### Seabright Wallet (development)
Open **Play Seabright Wallet** on the phone dashboard for the offline, fictional wallet with a lilac/violet design, animated original Pip savings companion, tier cards, pending payouts, ATM flows and simulated transfers. Its virtual credits (VB) are completely separate from real manual financial records. On eligible iPhones, open the wallet's **Live** menu to explicitly start or stop a native Live Activity showing only fictional goal progress. No real payments, Cash App transaction integration or cross-device sync is provided by this game. Build the offline resource as described in [BUILD.md](BUILD.md).

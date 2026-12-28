# Architecture

| Component | Responsibilities |
|---|---|
| iPhone/BuckMe.swift | SwiftUI wallet/dashboard, activity, local contacts, Studio, QR and external handoff |
| iPhone/Tools.swift | Keychain-backed AES-GCM ledger, receipt recognition, reminders, Wallet/3D tools |
| iPhone/PaymentHandoff.swift | Foundation-only allowlist for public Cashtag links |
| iPhone/StickerStudio.swift | Local original sticker previews/search/favorites; finite motion |
| Android/MainActivity.java | Native Java screens, local preferences, ledger handling, QR, OCR, external handoff |
| Android/Vault.java | Android Keystore AES-GCM ledger |
| Android/PaymentHandoff.java | Java-only Cashtag link validation |
| Android/StickerStudio.java | Local sticker previews/search/favorites |
| art.cjs / stickers.cjs | Shared original artwork generation into drawable-nodpi; used by both clients |
| project.yml / Widget / Shared | XcodeGen iPhone and widget extension; shared goal model |
| Wear / Watch | Experimental separately compiled wearable companions, no shared sync |
| Wallet/make_pass.py | Pass generation tooling, requires appropriate external signing |
| docs | Static public website and existing artwork, proposed Pages source |

Data boundaries: ledger uses local encrypted storage; preferences, contacts, goals, artwork and profile data are not all covered by ledger encryption. External sharing exports plaintext by choice. OS lock gates access but is not server authentication. No production API or backend exists.

Compatibility decisions: append theme indices rather than renumber; retain 20 card slots, existing app IDs and all saved keys. BM1 codes remain cosmetic only. Add separate handoff validator instead of replacing payment architecture. No simulated provider transactions.

## Buck World and reaction expansion

- `iPhone/WorldState.swift` and `Android/WorldState.java` implement equivalent bounded integer fictional-credit rules. Their BW1 serialized state lives only in iOS `world.state.v1` and Android `buck_world_v1` preferences; no real ledger, Cashtags, bank data or payment APIs are accessed. Invalid game state resets to defaults; clock rollback does not unlock claimed daily jobs. UTC rollover is local, not an anti-cheat or server guarantee.
- `iPhone/BuckWorld.swift` and `Android/BuckWorld.java` implement the fictional city, local rewards, jobs, cosmetic shop, reset and personality options. `CosmeticBurst` on each platform renders a bounded one-shot preview or reward effect, respecting animation and power preferences; never indicates completion of a real payment.
- Sticker Studio includes 14 original generated art assets plus seven system emoji; request notes append selected Unicode emoji. Mature gesture stays hidden unless enabled. Favorites retain existing keys.
- Tests: `tests/WorldStateTest.java`, `tests/world-swift/main.swift`, `tests/check-art.cjs`. CI executes them before packaging.

## Seabright Wallet web prototype

The separate `web-wallet` uses React/Vite/Tailwind, Framer Motion, Lucide and a deterministic integer state transition module, with local storage key `buck-world-web-wallet-v1`. The simulator's caps, FIFO pending payouts, explicit irreversible vault lock and ATM-selected operations are unit tested. It shares no storage or verified finance fields with native apps, and contains no backend. Web audio is synthesized and muted by default. Native ActivityKit uses `WorldActivity` attributes for optional local fictional world progress and generic events; it is independent of `GoalStatus` and the web island. Native ActivityKit has iOS 16.2+ availability, local opt-in, explicit End and a ten-minute stale date. No push token or financial data.

## Embedded Seabright Wallet
The native phone apps now open the same fictional wallet from their dashboard. Vite builds an offline, single-file resource via `npm run native`; original Pip PNGs are inlined, and its content security policy denies external resources/network. Android serves the packaged resource from an isolated synthetic HTTPS origin with external navigation, file/content access and network denied. iOS loads only the packaged local HTML and bridges bounded versioned JSON to the separate `world.wallet.native.v1` preference. Neither implementation reads the manual ledger, shares the browser's saved game, or synchronizes between devices. All VB values are fictional. Native OS chrome is used rather than a fake status bar. The optional Seabright ActivityKit action shares only a tier number and savings progress; it is separate from Buck World, becomes stale after ten minutes and requires explicit opt-in. Device support and signing must be verified separately.

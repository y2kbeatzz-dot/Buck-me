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

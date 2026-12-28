# Payment boundaries and integrations

| Capability | Status |
|---|---|
| Public Cash App Cashtag profile link and QR | External HTTPS handoff; user confirms recipient and enters amount in Cash App |
| Request note/share | User-shared message, not a provider-issued request or confirmation |
| Manual entries, savings, receipts from photos | User-maintained records, not verified financial statements |
| Apple/Google Wallet setup | User follows issuer/system setup for eligible real cards; decorative cards cannot pay |
| Direct send/receive, provider-linked history/receipts, bank sync, issuance | Not available |
| Sandbox backend / debit processor | Not configured; no fake provider simulation |

New phone validators restrict Cashtags to 1–20 ASCII alphanumeric characters including a letter (existing app convention), allow optional leading $, and build only the public cash.app HTTPS URL. This is not ownership verification. Do not infer successful payment from a URL opening, app return, user narrative, or a UI effect. Existing QR and sharing remain external. Confirm provider-specific availability and fees directly with the provider; no fee schedule or API agreement has been verified.

Before implementing a real provider seek owner confirmation of provider, supported market, account/approval, data handling and scope. Design server-authorized intents in integer minor units, provider tokenization/hosted fields, idempotency with durable unique request IDs, verified webhooks and reconciliation. Separate test and production environments/accounts; never ship credentials or allow debug flags to bypass payment controls. Only provider-verified status can drive payment success/failure effects. No direct Cash App credential collection, scraping or impersonation.

## Official-provider research (reviewed 2026-12-27)
- [Cash App Pay partner documentation](https://developers.cash.app/cash-app-pay-partner-api/guides/partnerships/partner-with-cash-app-pay) describes approval for PSP/e-commerce partners and merchant adoption via supported services. [Integration basics](https://developers.cash.app/cash-app-pay-partner-api/guides/technical-guides/cash-app-pay-integration-basics) describes a merchant checkout client and server-side integration. Neither source establishes a general third-party consumer-to-consumer Cash App transfer API. Continue the existing public profile handoff until provider approval for a specific supported product exists.
- [Apple Pay configuration](https://developer.apple.com/documentation/xcode/configuring-apple-pay-support) requires an entitlement, merchant identifier and payment processing certificate for in-app purchases. [Tap to Pay on iPhone](https://developer.apple.com/tap-to-pay/) requires an eligible PSP, Apple entitlement and app review for merchant acceptance. These are not a general peer-to-peer transfer facility or card issuer.
- Provider approval, eligibility, fee terms, bank-link scope, privacy and backend credentials remain unconfirmed. Do not add real API credentials or promise an unsupported transfer. Buck World is a wholly fictional offline cosmetic game and not a provider sandbox; it cannot simulate or confirm real payment states.

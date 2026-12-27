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

# Buck Me v3.0 roadmap

## Milestone A — stable foundation (this PR)
- [x] Review latest releases, source, CI cancellations, contributor branches, open PRs and issues.
- [x] Persistent project and collaboration documentation; explicit safe payment boundary.
- [x] Independent non-cancelling mobile builds, artifact retention, tagged draft release gate.
- [x] Cross-platform public profile URL validation and CI unit tests.
- [x] Validate the initial v3 foundation in CI (run 52171249455).
- [x] Validate updated Android action versions on CI (run 52173633576).
- [x] Intel default runner and Node 24 action versions validated in CI (52176038287); alpha.1 published from the validated head.
- [ ] Test physical iOS/Android/watch devices and migration.

## Milestone B — original visual identity
- [x] Initial six original cosmetic stickers, local search and favorites, finite previews.
- [x] Six new color palettes appended without changing existing indices.
- [x] App/OS motion settings and low-power guard for card/preview effects.
- [x] Expand to 14 original designs and 7 additional system emoji reactions; search, favorites, recent, opt-in mature reaction, sharing and request-note picker.
- [ ] Share actual custom sticker images, cross-device reactions and connected notifications.
- [x] Reusable finite money/emoji burst for fictional rewards and previews, skip-enabled animated iPhone splash and Android logo entrance, motion preferences and OS power guard.
- [ ] Further original animations, backgrounds, animated manual balances, battery profiling, optional original sound effects.
- [ ] Dark/light mode, full wallpaper/GIF/font/gradient/button customization, theme import/export and decorative card studio refinements.

## Milestone C — payment and security
- [ ] Confirm provider approval, countries, fees, terms, business use case and legal/security review.
- [ ] Design service with authentication, authorization, integer money, provider-hosted tokenization, idempotency, signed webhook verification, rate limiting and reconciliation.
- [ ] Sandbox flow, requests/links, QR, verified receipts/statuses, recoverable failures; no production until independently verified.
- [ ] Review device auth, local encryption/backup, session expiry, account deletion/export, privacy, dependency/secret scans, data retention, abuse/reporting.

## Milestone D — local + connected personalization
- [ ] Buck Tags/profile picture/banner and custom profile themes; contacts favorites, privacy, blocking/reporting only after server support.
- [x] Offline Buck World: fictional VB, daily drop, four Seabright City districts, jobs, XP, four cosmetic badges/outfits, personality modes, local save and reset.
- [ ] Expand into richer local minigames, achievement cards, seasonal events, original city map and cosmetics. Connected social feed and virtual transfers require separate backend/privacy scope; no artificial remote accounts or live leaderboards.
- [ ] Developer dashboard diagnostics, version, safe feature flags, sandbox/preview and release links.
- [ ] Improve contributor page, website previews, theme/emoji gallery, FAQ and review privacy policy; enable Pages via maintainer.

## Release gate
- [ ] Review all issues/PRs, platform and wearable builds, automated and device tests, signed package handling, existing data migration, accessibility, threat model, dependency/secret scans, artifact hashes, current documentation and provider approvals for any enabled payment features.
- [ ] Bump package versions/build numbers together only when release scope is confirmed. Tag reviewed main commit, inspect CI draft and install packages. Publish only after successful checks and maintainer review.

### Seabright Wallet prototype
- [x] Playable independent fictional wallet with separate browser data, caps, tiers, FIFO overflow queue, ATM map, virtual contacts and irreversible vault.
- [x] Motion, original foil card themes, audio feedback, original map, interactive story testing and simulated status island.
- [x] Native opt-in ActivityKit implementation for Buck World progress, pending native CI and supported-device verification.
- [ ] Review native device signing/installation and Live Activity behavior; decide whether to port web game rules into native apps.
- [ ] Review web demo and authorize static deployment; keep real provider integration independent.

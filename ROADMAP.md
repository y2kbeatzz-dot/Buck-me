# Buck Me v3.0 roadmap

## Milestone A — stable foundation (this PR)
- [x] Review latest releases, source, CI cancellations, contributor branches, open PRs and issues.
- [x] Persistent project and collaboration documentation; explicit safe payment boundary.
- [x] Independent non-cancelling mobile builds, artifact retention, tagged draft release gate.
- [x] Cross-platform public profile URL validation and CI unit tests.
- [x] Validate the initial v3 foundation in CI (run 52171249455).
- [x] Validate updated Android action versions on CI (run 52173633576).
- [ ] Validate updated iOS action versions and new default Intel runner on CI; test physical iOS/Android/watch devices and migration.

## Milestone B — original visual identity
- [x] Initial six original cosmetic stickers, local search and favorites, finite previews.
- [x] Six new color palettes appended without changing existing indices.
- [x] App/OS motion settings and low-power guard for card/preview effects.
- [ ] Remaining requested original emoji pack, keyboard, shareable art/reactions, payment notes.
- [ ] Reusable money/coin/trail/confetti/hologram effects, animated balances (manual only), backgrounds, navigation, app icon/splash, battery profiling and reduced-motion coverage. Original optional sound/haptics.
- [ ] Dark/light mode, full wallpaper/GIF/font/gradient/button customization, theme import/export and decorative card studio refinements.

## Milestone C — payment and security
- [ ] Confirm provider approval, countries, fees, terms, business use case and legal/security review.
- [ ] Design service with authentication, authorization, integer money, provider-hosted tokenization, idempotency, signed webhook verification, rate limiting and reconciliation.
- [ ] Sandbox flow, requests/links, QR, verified receipts/statuses, recoverable failures; no production until independently verified.
- [ ] Review device auth, local encryption/backup, session expiry, account deletion/export, privacy, dependency/secret scans, data retention, abuse/reporting.

## Milestone D — local + connected personalization
- [ ] Buck Tags/profile picture/banner and custom profile themes; contacts favorites, privacy, blocking/reporting only after server support.
- [ ] Cosmetic levels/rewards/collectibles/title achievements, no gambling or real-money balance.
- [ ] Developer dashboard diagnostics, version, safe feature flags, sandbox/preview and release links.
- [ ] Improve contributor page, website previews, theme/emoji gallery, FAQ and review privacy policy; enable Pages via maintainer.

## Release gate
- [ ] Review all issues/PRs, platform and wearable builds, automated and device tests, signed package handling, existing data migration, accessibility, threat model, dependency/secret scans, artifact hashes, current documentation and provider approvals for any enabled payment features.
- [ ] Bump package versions/build numbers together only when release scope is confirmed. Tag reviewed main commit, inspect CI draft and install packages. Publish only after successful checks and maintainer review.

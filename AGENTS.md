# Buck Me — persistent contributor and agent instructions

Creator: Ksyusha (Ксюша), GitHub [y2kbeatzz-dot](https://github.com/y2kbeatzz-dot).
Collaborator: [DJClassicShadow](https://github.com/DJClassicShadow).
AI development assistance: ChatGPT by OpenAI (not a human developer or GitHub identity).

## Start every session
1. Fetch/review the repository, active branches, current main SHA, recent commits, open PRs/issues and CI runs. Read DEVELOPMENT_STATUS.md, PROJECT_CONTEXT.md, ARCHITECTURE.md, ROADMAP.md, PAYMENT_INTEGRATION.md and relevant source before editing.
2. Respect existing contributors, package identifiers, data keys, theme/card indices and working features. Do not reset, force-push, overwrite unrelated changes or merge another contributor's work without review.
3. Create a feature branch from the reviewed base, make focused commits, run tests, and open a PR. Review the diff for security and compatibility. Do not merge or publish without maintainer review and passing required checks.
4. Update DEVELOPMENT_STATUS.md at session end with files, checks and honest known limitations. Update related docs/roadmap/changelog; identify AI assistance in the PR. Do not claim unavailable checks passed.

## Guardrails
- Buck Me is an independent tracker, not a bank, Cash App clone, or issuer; no real balances, transfer confirmations, receipts, or live payment status without authorized provider evidence. The external Cash App handoff never verifies a transfer. A sandbox must be unmistakably labeled and isolated.
- Do not store raw card numbers, PINs, security codes, secrets, signing material, or personal financial data in source, logs, screenshots or diagnostics. No real user data in tests. Preserve AES-GCM storage and authentication controls.
- New provider integrations require maintainer-confirmed provider approval, region/compliance scope, backend authorization, idempotency, webhook verification, and a separate sandbox before enabling production.
- Original art and branding only; no Rockstar/Cash App assets or UI copies. Respect system Reduce Motion, battery saver and app settings; no motion-only feedback.
- Fix root causes, keep native architecture unless a reviewed design warrants change, test on both platforms, preserve watch/widget behavior, and document signing/migration risks.
- Use semantic versioning. Do not bump to v3.0.0 or tag until roadmap release gates pass. Tag a reviewed main commit; workflow creates a draft only after builds succeed. Maintainers validate devices and publish manually.

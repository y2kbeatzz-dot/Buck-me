# Known issues and limitations

- v3 foundation run 52170763738 failed because a hosted macOS runner was not acquired; Android succeeded. Run 52171249455 then passed both platforms and experimental wearables. Run 52173633576 then passed Android/Wear on Node 24 actions but failed to allocate a hosted ARM macOS runner again. Intel macOS is now the default, with ARM manual fallback; Intel CI subsequently passed on run 52176038287. Hosted capacity is outside repository control. Physical-device validation remains pending.
- Android debug signing keys change on fresh runners; unsigned iPhone/widget/watch packages require authorized signing. Uninstall can destroy data. Stable production signing and encrypted restore are not implemented.
- The local manual ledger is encrypted but other settings/profile/contacts/images are not fully covered. Full account/session/backend controls do not exist.
- Cash App links only (not real payment execution): no provider credentials, backend, merchant authorization, verified receipt, status, bank link or live balance.
- Local-only profiles/contacts, no account sync or community service; watch apps independent.
- Sticker art expands to fourteen designs plus seven system emoji in this development branch. Theme additions are accent presets, not a full appearance engine. Animation and visual behavior require physical-device review.
- Pages was disabled at baseline; repository maintainer needs to enable Pages from main /docs after review. Legal/privacy notice still needs maintainer review and copyright/license selection.

- Buck World is local-only, with simple tap-to-complete fictional jobs and four districts. Device clock advances or preference editing may affect state; no competitive or monetary value. No online transfers, users, multiplayer or public social activity.

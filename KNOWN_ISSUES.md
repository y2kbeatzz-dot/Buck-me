# Known issues and limitations

- Latest baseline v2.2.0 CI ran successfully; earlier iOS jobs cancelled. New CI is unverified until a real run completes. No physical device validation in this session.
- Android debug signing keys change on fresh runners; unsigned iPhone/widget/watch packages require authorized signing. Uninstall can destroy data. Stable production signing and encrypted restore are not implemented.
- The local manual ledger is encrypted but other settings/profile/contacts/images are not fully covered. Full account/session/backend controls do not exist.
- Cash App links only (not real payment execution): no provider credentials, backend, merchant authorization, verified receipt, status, bank link or live balance.
- Local-only profiles/contacts, no account sync or community service; watch apps independent.
- Sticker art currently covers six designs and preview animations only; theme additions are accent presets, not a full appearance engine.
- Pages was disabled at baseline; repository maintainer needs to enable Pages from main /docs after review. Legal/privacy notice still needs maintainer review and copyright/license selection.

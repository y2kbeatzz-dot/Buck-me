# Buck Me — native interaction refresh

## Reference workflow

Read [Open UI AI.md](https://github.com/21ar/open-ui/blob/main/AI.md), the [Apple app guide](https://github.com/21ar/open-ui/blob/main/guides/apps/apple-476432a3/DESIGN.md), the following entry guides, and sampled the actual downloaded videos. The reference-code CSV confirmed the legacy IDs (including leading zeroes). The full 17 MB shots JSON could not be retrieved through the connector; the exact entry guides and recording paths were used instead.

| Recording | Observation from sampled frames | Buck Me adaptation |
| --- | --- | --- |
| [1540973130](https://github.com/21ar/open-ui/blob/main/guides/references/1540973130/DESIGN.md) | The photograph remains prominent; its chosen style, label and action change together across pages. | Preview Buck Me's original card artwork in a separate draft picker. Swipe or use buttons. Apply explicitly, or cancel without saving. |
| [1683741663](https://github.com/21ar/open-ui/blob/main/guides/references/1683741663/DESIGN.md) | A half-height sheet grows into a taller task-specific sheet; each step has a focused action. | Separate input and review for payments, with native modal presentation and explicit editing. iOS requests also have a review stage. |
| [1304148941](https://github.com/21ar/open-ui/blob/main/guides/references/1304148941/DESIGN.md) | The selection remains anchored in a consistent control region. | Keep card navigation near the card and use bounded previews, state-aware buttons, input feedback, and motion preferences. |

No Apple graphics, layouts or recorded assets are included. Existing Buck Me card artwork, colors, data keys, Cashtag validation, ledger and local savings storage remain intact. The watch apps and package versions are unchanged. The payment screen does not send money: the external Cash App handoff still requires the user to enter and verify the amount and recipient.

## Automated checks

```sh
swiftc Shared/DesignInteraction.swift Tests/DesignInteractionTests.swift -o /tmp/buckme-design-tests
/tmp/buckme-design-tests

javac -d /tmp/buckme-tests Android/DesignInteraction.java Tests/DesignInteractionTest.java
java -cp /tmp/buckme-tests com.ksyusha.buckme.DesignInteractionTest
```

Android policy tests passed locally. The Android Java sources were parsed with the JDK compiler. Both language-specific tests are integrated into the existing mobile build workflow. Swift and full native builds require the appropriate SDK/toolchain.

## Manual device checklist (not yet run)

- Wallet: a short drag restores the resting card. A long horizontal drag or sufficiently fast horizontal flick advances the card once. A vertical or diagonal scroll does not select. Interruption restores the card; repeated flip taps do not corrupt the Android flip state.
- Preview: navigate all 20 cards; first and last controls disable at their respective boundaries. Cancel, Back, or swipe down leaves the selected design unchanged. Apply, close, re-open and restart: the saved card remains selected. Verify custom art.
- Payment: invalid Cashtag or invalid amount remains on the form. Valid input leads to a review (no payment has occurred). Edit preserves draft fields. Cancel/close does not make a transaction. Open Cash App only with explicit confirmation.
- Narrow portrait and wide/landscape: check long titles, Dynamic Type / Android font scaling, keyboard-visible sheets and scrolling. Verify focus returns to the opener; verify VoiceOver/TalkBack access and alternate controls without gestures.
- With reduced motion: verify immediate card change, no tilt/flip/release animation and accessible arrow controls. With muted haptics: verify no selection vibration.
- Existing manual records, per-card nicknames, QR, custom artwork and savings goals remain accessible; check on a disposable test install, not a production ledger.

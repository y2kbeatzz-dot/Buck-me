# Buck World — Seabright Wallet

A working local-only fictional wallet game, built using React, TypeScript-free JavaScript, Vite, Tailwind CSS, Lucide and Framer Motion; no backend or financial provider. The visual identity, map, merchants, co-owners and card design are original. No bank card numbers or security codes are generated. VB is a fictional integer unit.

## Run

```sh
npm ci
npm test
npm run dev
```

Open the URL printed by Vite. Production build: `npm run build`, then `npm run preview`. Deploy the contents of dist to a static hosting service; base is relative. Browser tests: `npx playwright install chromium`, `npm run build`, `node tests/browser-smoke.mjs`.

## Rules

Pocket Cash: 1,500 VB initially, cap 20,000. Purchases below 1,000 use cash, otherwise checking; no fallback. Checking: 2,400 VB, capped by tier; incoming overflow goes into a FIFO pending queue, claim up to available room. Family Savings: 100 VB, one-way locked; no gameplay cap (safe-integer technical bound). Milestones 5,000 / 10,000 / 100,000 unlock Sterling / Aurum / Obsidian, with checking caps 15,000 / 100,000 / 500,000 / 2,000,000. 500,000 is the final savings goal. Perks are fictional badge labels, not applied discounts. Story testing only unlocks tiers; reset restores initial balances. Cash deposits/withdrawals require a selected map location. Local peer requests move no money until simulated acceptance; all operations are virtual. No connected accounts or network transfers.

The simulated Dynamic Island in the web UI shows game events; it does not access iOS hardware. The sibling native iOS app has a separate opt-in ActivityKit integration for native Buck World progress on supported devices, not web data. Native and web states are not synchronized. Local storage is validated but not an anti-cheat or secure ledger. Do not enter personal or payment data. Mute is off by default (sound disabled until enabled); system reduced-motion is respected. The user can reset exclusively this demo's data.

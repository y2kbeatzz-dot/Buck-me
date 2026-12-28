import test from "node:test";
import assert from "node:assert/strict";
import {
  fresh,
  transition,
  load,
  total,
  pendingTotal,
  tierIndex,
  room,
  KEY,
  ATMS,
} from "../src/wallet.js";
const apply = (s, a) => {
  const r = transition(s, a);
  assert.equal(r.ok, true, r.message);
  return r.state;
};
const reject = (s, a) => {
  const before = JSON.stringify(s),
    r = transition(s, a);
  assert.equal(r.ok, false);
  assert.equal(JSON.stringify(s), before);
  assert.equal(r.state, s);
};
test("start, purchase threshold and no fallback", () => {
  let s = fresh();
  assert.deepEqual([s.cash, s.checking, s.vault], [1500, 2400, 100]);
  s = apply(s, { type: "purchase", amount: 999 });
  assert.equal(s.cash, 501);
  s = apply(s, { type: "purchase", amount: 1000 });
  assert.equal(s.checking, 1400);
  reject(s, { type: "purchase", amount: 999 });
  reject(s, { type: "purchase", amount: 1401 });
});
test("overflow FIFO and partial claim", () => {
  let s = apply(fresh(), { type: "income", amount: 20000 });
  assert.equal(s.checking, 15000);
  assert.equal(pendingTotal(s), 7400);
  s = apply(s, { type: "income", amount: 800 });
  assert.equal(s.pending.length, 2);
  reject(s, { type: "claim" });
  s = apply(s, { type: "purchase", amount: 7500 });
  s = apply(s, { type: "claim" });
  assert.equal(s.checking, 15000);
  assert.equal(pendingTotal(s), 700);
  assert.equal(s.pending.length, 1);
});
test("one way savings and tier upgrades", () => {
  let s = apply(fresh(), { type: "income", amount: 15000 });
  reject(s, { type: "lock", amount: 4900 });
  const start = total(s);
  s = apply(s, { type: "lock", amount: 4900, confirmed: true });
  assert.equal(tierIndex(s), 1);
  assert.equal(s.vault, 5000);
  assert.equal(total(s), start);
  s = apply(s, { type: "claim" });
  s = apply(s, { type: "lock", amount: 5000, confirmed: true });
  assert.equal(tierIndex(s), 2);
  s = apply(s, { type: "income", amount: 120000 });
  s = apply(s, { type: "lock", amount: 90000, confirmed: true });
  assert.equal(tierIndex(s), 3);
  reject(s, { type: "story", level: 0 });
  reject(s, { type: "withdraw", amount: 10 });
});
test("ATM limits and conservation", () => {
  let s = apply(fresh(), { type: "income", amount: 14000 });
  reject(s, { type: "deposit", amount: 500, atm: ATMS[0].id });
  reject(s, { type: "withdraw", amount: 1000, atm: "fake" });
  const before = total(s);
  s = apply(s, { type: "withdraw", amount: 13000, atm: ATMS[0].id });
  s = apply(s, { type: "deposit", amount: 3000, atm: ATMS[0].id });
  assert.equal(total(s), before);
  s = apply(s, { type: "income", amount: 13000 });
  reject(s, { type: "withdraw", amount: 9000, atm: ATMS[0].id });
});
test("peer transfers and explicit simulated acceptance", () => {
  let s = fresh();
  let initial = total(s);
  s = apply(s, { type: "send", amount: 500, contact: "Mina" });
  assert.equal(s.contacts.Mina, 3000);
  s = apply(s, { type: "request", amount: 1500, contact: "Mina" });
  assert.equal(s.checking, 1900);
  let id = s.requests[0].id;
  s = apply(s, { type: "accept", id });
  assert.equal(s.checking, 3400);
  assert.equal(total(s), initial);
  reject(s, { type: "accept", id });
  reject(s, { type: "send", amount: 100, contact: "Río" });
});
test("bad values and corrupt storage", () => {
  let s = fresh();
  for (const n of [0, -1, Infinity, NaN, 1.5, Number.MAX_SAFE_INTEGER])
    reject(s, { type: "income", amount: n });
  assert.equal(load(JSON.stringify({ ...s, cash: 99999 })).recovered, true);
  assert.equal(load("broken").recovered, true);
  assert.deepEqual(load(JSON.stringify(s)).state, s);
  assert.equal(load(null).recovered, false);
});
test("randomized valid state and cash conservation", () => {
  let s = fresh();
  let seed = 1234;
  const random = (n) => {
    seed = (seed * 1664525 + 1013904223) >>> 0;
    return seed % n;
  };
  for (let i = 0; i < 20000; i++) {
    const type = [
      "purchase",
      "income",
      "claim",
      "lock",
      "deposit",
      "withdraw",
      "send",
      "request",
    ][random(8)];
    const amount = 1 + random(30000);
    let r = transition(s, {
      type,
      amount,
      confirmed: true,
      atm: ATMS[0].id,
      contact: "Mina",
    });
    if (r.ok) {
      const delta = total(r.state) - total(s);
      assert.equal(
        delta,
        type === "income" ? amount : type === "purchase" ? -amount : 0,
      );
      s = r.state;
      assert.equal(load(JSON.stringify(s)).recovered, false);
      assert.ok(room(s) >= 0);
    } else assert.equal(r.state, s);
  }
});

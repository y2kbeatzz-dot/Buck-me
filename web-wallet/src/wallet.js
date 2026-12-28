export const KEY = "buck-world-web-wallet-v1";
export const POCKET_CAP = 20000;
export const LIMIT = Number.MAX_SAFE_INTEGER;
export const TIERS = [
  {
    name: "Base",
    cap: 15000,
    unlock: 0,
    goal: 5000,
    perk: "City access",
    tone: "base",
  },
  {
    name: "Sterling",
    cap: 100000,
    unlock: 5000,
    goal: 10000,
    perk: "20% fictional tram discount",
    tone: "silver",
  },
  {
    name: "Aurum",
    cap: 500000,
    unlock: 10000,
    goal: 100000,
    perk: "20% fictional workshop discount",
    tone: "gold",
  },
  {
    name: "Obsidian",
    cap: 2000000,
    unlock: 100000,
    goal: 500000,
    perk: "VIP fictional city perks",
    tone: "black",
  },
];
export const OWNERS = ["Río", "Mina"];
export const CONTACTS = ["Río", "Mina"];
export const MERCHANTS = [
  "Sunset Noodles",
  "Signal Arcade",
  "Chrome Workshop",
  "Moonrise Records",
  "Harbor Transit",
];
export const ATMS = [
  { id: "dock", name: "Sunset cashpoint", area: "Sunset Docks", x: 24, y: 65 },
  {
    id: "arcade",
    name: "Signal cashpoint",
    area: "Signal Arcade",
    x: 31,
    y: 26,
  },
  { id: "market", name: "Chrome branch", area: "Chrome Market", x: 70, y: 48 },
  {
    id: "tower",
    name: "Moonrise branch",
    area: "Moonrise Tower",
    x: 77,
    y: 16,
  },
];
const kinds = [
  "purchase",
  "income",
  "claim",
  "lock",
  "deposit",
  "withdraw",
  "send",
  "request",
  "accept",
];
const sources = ["CASH", "CHECKING", "VAULT", "PENDING", "CONTACT"];
const safe = (n) => Number.isSafeInteger(n) && n >= 0;
const amt = (n) => Number.isSafeInteger(n) && n > 0;
const sum = (a, b) => {
  if (!safe(a) || !safe(b) || a > LIMIT - b)
    throw Error("Demo storage limit reached");
  return a + b;
};
export const tierIndex = (s) =>
  Math.max(
    s.story,
    TIERS.reduce((v, t, i) => (s.vault >= t.unlock ? i : v), 0),
  );
export const tier = (s) => TIERS[tierIndex(s)];
export const pendingTotal = (s) =>
  s.pending.reduce((a, p) => sum(a, p.amount), 0);
export const total = (s) =>
  [
    s.cash,
    s.checking,
    s.vault,
    pendingTotal(s),
    ...Object.values(s.contacts),
  ].reduce(sum, 0);
export const room = (s) => tier(s).cap - s.checking;
export const fresh = () => ({
  v: 1,
  cash: 1500,
  checking: 2400,
  vault: 100,
  story: 0,
  owner: OWNERS[0],
  sound: false,
  contacts: { [OWNERS[0]]: 2500, [OWNERS[1]]: 2500 },
  pending: [],
  activity: [],
  requests: [],
  seq: 0,
});
const fail = (m) => {
  throw Error(m);
};
function validate(s) {
  if (
    !s ||
    s.v !== 1 ||
    !safe(s.cash) ||
    s.cash > POCKET_CAP ||
    !safe(s.checking) ||
    !safe(s.vault) ||
    !safe(s.story) ||
    s.story > 3 ||
    !OWNERS.includes(s.owner) ||
    typeof s.sound !== "boolean" ||
    !safe(s.seq) ||
    !s.contacts ||
    !CONTACTS.every((c) => safe(s.contacts[c])) ||
    Object.keys(s.contacts).length !== 2 ||
    !Array.isArray(s.pending) ||
    s.pending.length > 200 ||
    !Array.isArray(s.activity) ||
    s.activity.length > 80 ||
    !Array.isArray(s.requests) ||
    s.requests.length > 30
  )
    fail("Invalid saved demo");
  if (s.checking > tier(s).cap) fail("Checking over cap");
  const idOk = (id) => safe(id) && id > 0 && id <= s.seq;
  if (
    !s.pending.every((p) => p && idOk(p.id) && amt(p.amount)) ||
    new Set(s.pending.map((p) => p.id)).size !== s.pending.length ||
    !s.activity.every(
      (a) =>
        a &&
        idOk(a.id) &&
        kinds.includes(a.kind) &&
        sources.includes(a.source) &&
        amt(a.amount) &&
        OWNERS.includes(a.owner) &&
        typeof a.label === "string" &&
        a.label.length <= 100 &&
        safe(a.at),
    ) ||
    !s.requests.every(
      (r) => r && idOk(r.id) && amt(r.amount) && CONTACTS.includes(r.contact),
    ) ||
    new Set(s.requests.map((r) => r.id)).size !== s.requests.length
  )
    fail("Invalid saved records");
  total(s);
  return s;
}
export function load(raw) {
  try {
    return { state: validate(JSON.parse(raw)), recovered: false };
  } catch {
    return { state: fresh(), recovered: raw != null };
  }
}
const nextId = (s) => {
  s.seq = sum(s.seq, 1);
  return s.seq;
};
function log(s, kind, source, amount, label) {
  s.activity.unshift({
    id: nextId(s),
    kind,
    source,
    amount,
    label,
    owner: s.owner,
    at: Date.now(),
  });
  s.activity = s.activity.slice(0, 80);
}
function credit(s, n) {
  const applied = Math.min(room(s), n),
    held = n - applied;
  s.checking += applied;
  if (held) {
    if (s.pending.length === 200) {
      s.pending[199].amount = sum(s.pending[199].amount, held);
    } else {
      s.pending.push({ id: nextId(s), amount: held });
    }
  }
  return held;
}
export function transition(old, a) {
  try {
    validate(old);
    const s = structuredClone(old);
    let message = "",
      fx = "click";
    const n = a.amount;
    if (
      !["claim", "story", "owner", "sound", "accept"].includes(a.type) &&
      !amt(n)
    )
      fail("Enter a positive whole VB amount");
    switch (a.type) {
      case "sound":
        s.sound = !!a.value;
        break;
      case "owner":
        if (!OWNERS.includes(a.owner)) fail("Unknown co-owner");
        s.owner = a.owner;
        break;
      case "story":
        if (!safe(a.level) || a.level > 3) fail("Invalid chapter");
        if (a.level < s.story || a.level < tierIndex(s))
          fail("Story testing only unlocks tiers. Reset to start over.");
        s.story = a.level;
        message = "Story chapter unlocked";
        break;
      case "purchase": {
        let cash = n < 1000,
          k = cash ? "cash" : "checking";
        if (s[k] < n)
          fail(
            "Not enough " +
              (cash ? "Pocket Cash" : "Checking") +
              " for this purchase",
          );
        s[k] -= n;
        log(
          s,
          "purchase",
          cash ? "CASH" : "CHECKING",
          n,
          MERCHANTS.includes(a.merchant) ? a.merchant : "City purchase",
        );
        message = "Fictional purchase complete";
        break;
      }
      case "income": {
        const held = credit(s, n);
        log(
          s,
          "income",
          held === n ? "PENDING" : "CHECKING",
          n,
          "City job payout",
        );
        message = held
          ? "Checking limit reached • " +
            held.toLocaleString("en-US") +
            " VB held"
          : "Job payout added";
        fx = "coin";
        break;
      }
      case "claim": {
        let left = room(s),
          claimed = 0;
        if (!s.pending.length) fail("No pending payouts");
        if (!left) fail("Checking full — spend or unlock a tier first");
        while (left && s.pending.length) {
          const p = s.pending[0],
            take = Math.min(p.amount, left);
          p.amount -= take;
          left -= take;
          claimed += take;
          if (!p.amount) s.pending.shift();
        }
        s.checking += claimed;
        log(s, "claim", "PENDING", claimed, "Pending payout claimed");
        message = "Claimed " + claimed.toLocaleString("en-US") + " VB";
        fx = "coin";
        break;
      }
      case "lock":
        if (!a.confirmed) fail("Confirm the irreversible vault lock");
        if (n > s.checking) fail("Not enough Checking");
        s.vault = sum(s.vault, n);
        s.checking -= n;
        log(s, "lock", "VAULT", n, "Family Savings locked");
        message = "Vault sealed • fictional savings locked";
        fx = "vault";
        break;
      case "deposit":
      case "withdraw": {
        if (!ATMS.some((p) => p.id === a.atm))
          fail("Visit a city cashpoint first");
        if (a.type === "deposit") {
          if (n > s.cash) fail("Not enough Pocket Cash");
          if (n > room(s)) fail("Checking limit reached");
          s.cash -= n;
          s.checking += n;
          message = "Cash deposited";
        } else {
          if (n > s.checking) fail("Not enough Checking");
          if (n > POCKET_CAP - s.cash) fail("Pocket Cash full (20,000 VB max)");
          s.checking -= n;
          s.cash += n;
          message = "Cash dispensed";
        }
        log(s, a.type, "CASH", n, ATMS.find((p) => p.id === a.atm).name);
        fx = "coin";
        break;
      }
      case "send": {
        if (!CONTACTS.includes(a.contact) || a.contact === s.owner)
          fail("Choose the other co-owner");
        if (n > s.checking) fail("Not enough Checking");
        s.checking -= n;
        s.contacts[a.contact] = sum(s.contacts[a.contact], n);
        log(s, "send", "CONTACT", n, "Sent to " + a.contact);
        message = "Local fictional transfer recorded";
        fx = "coin";
        break;
      }
      case "request": {
        if (!CONTACTS.includes(a.contact) || a.contact === s.owner)
          fail("Choose the other co-owner");
        if (s.requests.length >= 30) fail("Resolve an existing request first");
        s.requests.push({ id: nextId(s), contact: a.contact, amount: n });
        log(s, "request", "CONTACT", n, "Requested from " + a.contact);
        message = "Local request recorded • no funds moved";
        break;
      }
      case "accept": {
        const r = s.requests.find((r) => r.id === a.id);
        if (!r) fail("Request no longer exists");
        if (r.amount > s.contacts[r.contact])
          fail("Fictional contact has insufficient balance");
        s.contacts[r.contact] -= r.amount;
        const held = credit(s, r.amount);
        s.requests = s.requests.filter((p) => p.id !== a.id);
        log(
          s,
          "accept",
          "CONTACT",
          r.amount,
          "Simulated response from " + r.contact,
        );
        message = held
          ? "Response received • overflow held"
          : "Simulated response received";
        fx = "coin";
        break;
      }
      default:
        fail("Unknown action");
    }
    validate(s);
    const upgraded = tierIndex(s) > tierIndex(old);
    return {
      ok: true,
      state: s,
      message,
      fx: upgraded ? "tier" : fx,
      upgraded,
    };
  } catch (e) {
    return {
      ok: false,
      state: old,
      message: e.message,
      fx: "error",
      upgraded: false,
    };
  }
}

import React, { useEffect, useRef, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  AnimatePresence,
  motion,
  useMotionValue,
  useSpring,
  useMotionValueEvent,
  useReducedMotion,
  MotionConfig,
} from "framer-motion";
import {
  ArrowDownLeft,
  ArrowUpRight,
  ArrowLeftRight,
  ArrowRight,
  Wallet,
  Landmark,
  MapPin,
  House,
  Layers3,
  LockKeyhole,
  ShieldCheck,
  Volume2,
  VolumeX,
  RotateCcw,
  Wifi,
  BatteryFull,
  Signal,
  Check,
  ChevronRight,
  ChevronLeft,
  X,
  Coins,
  Sparkles,
  Clock3,
  Delete,
  Menu,
  Radio,
  Info,
  Target,
  Disc3,
  ShoppingBag,
  Ticket,
  Heart,
  RadioTower,
} from "lucide-react";
import {
  KEY,
  POCKET_CAP,
  TIERS,
  OWNERS,
  MERCHANTS,
  ATMS,
  fresh,
  load,
  transition,
  tierIndex,
  tier,
  pendingTotal,
  room,
} from "./wallet.js";
import { playFx } from "./sound.js";
import "./style.css";
import "./playful.css";
import pip0 from "./assets/pip0.png";
import pip1 from "./assets/pip1.png";
import pip2 from "./assets/pip2.png";
import pip3 from "./assets/pip3.png";
const PIP = [pip0,pip1,pip2,pip3];
const nativeShell = Boolean(window.BuckNative) || new URLSearchParams(window.location.search).has("native");
const nativeReduced = Boolean(window.BuckNative?.reduceMotion) || new URLSearchParams(window.location.search).get("motion")==="0";
function SavingsBuddy({ stage, reactTo }) {
  const systemReduce=useReducedMotion(); const reduce=systemReduce || nativeReduced;
  const names=["Little by little","Nice progress!","Look at us grow!","Savings superstar!"];
  return <div className={"buddy-scene buddy-"+stage}>
    <span className="buddy-tag"><Sparkles size={12}/> PIP • {names[stage]}</span>
    <motion.img key={stage+"-"+reactTo} src={PIP[stage]} alt={["A small worried mint star with a coin","A smiling mint star with coins","An excited mint star with a crown","A crowned mint star with savings and a sprout"][stage]} initial={reduce?false:{scale:.86,y:7,rotate:-5}} animate={{scale:1,y:0,rotate:0}} transition={reduce?{duration:0}:{type:"spring",stiffness:220,damping:13}}/>
    <span className="buddy-float">✦</span>
  </div>;
}
const fmt = (n) => Math.round(n).toLocaleString("en-US");
const money = (n) => fmt(n) + " VB";
const labels = {
  purchase: "Purchase",
  income: "Job payout",
  claim: "Claimed",
  lock: "Locked",
  deposit: "ATM deposit",
  withdraw: "ATM withdrawal",
  send: "Sent",
  request: "Request only",
  accept: "Simulated response",
};
const tabs = [
  ["Home", House],
  ["Transfer", ArrowLeftRight],
  ["ATM Map", MapPin],
  ["Tiers", Layers3],
];
const initial = () => {
  try {
    return load(window.BuckNative ? (window.BuckNative.initial || null) : localStorage.getItem(KEY));
  } catch {
    return { state: fresh(), recovered: false, disabled: true };
  }
};
function Brand({ size = 30 }) {
  const systemReduce = useReducedMotion(); const reduce=systemReduce || nativeReduced;
  return (
    <svg
      aria-hidden="true"
      width={size}
      height={size}
      viewBox="0 0 48 48"
      fill="none"
    >
      <motion.path
        d="M5 8H26L18 22H29L15 40L42 15H26L33 8"
        stroke="currentColor"
        strokeWidth="4"
        strokeLinejoin="round"
        strokeLinecap="round"
        initial={{ pathLength: reduce ? 1 : 0 }}
        animate={{ pathLength: 1 }}
        transition={{ duration: reduce ? 0 : 0.68 }}
      />
    </svg>
  );
}
function Balance({ value, small = false }) {
  const systemReduce = useReducedMotion(), reduce=systemReduce || nativeReduced,
    spring = useSpring(value, { stiffness: 145, damping: 25, mass: 0.7 }),
    [shown, setShown] = useState(value),
    [delta, setDelta] = useState(null),
    last = useRef(value),
    seq = useRef(0);
  useMotionValueEvent(spring, "change", (v) =>
    setShown(Math.max(0, Math.min(Number.MAX_SAFE_INTEGER, Math.round(v)))),
  );
  useEffect(() => {
    const diff = value - last.current;
    last.current = value;
    if (reduce) {
      spring.jump(value);
      setShown(value);
    } else spring.set(value);
    if (!diff) return;
    const id = ++seq.current;
    setDelta({ value: diff, id });
    const timer = setTimeout(() => setDelta(null), 1000);
    return () => clearTimeout(timer);
  }, [value, reduce, spring]);
  return (
    <span
      className={"balance " + (small ? "small" : "")}
      style={{
        fontSize:
          fmt(value).length > 10 ? (small ? "14px" : "23px") : undefined,
      }}
      aria-label={money(value)}
    >
      <span aria-hidden="true">
        {fmt(shown)} <span className="unit">VB</span>
      </span>
      <AnimatePresence>
        {delta && !reduce && (
          <motion.span
            key={delta.id}
            className={"delta " + (delta.value < 0 ? "minus" : "")}
            initial={{ opacity: 0, y: 8 }}
            animate={{ opacity: 1, y: -18 }}
            exit={{ opacity: 0, y: -30 }}
          >
            {delta.value > 0 ? "+" : "−"}
            {fmt(Math.abs(delta.value))}
          </motion.span>
        )}
      </AnimatePresence>
    </span>
  );
}
function Card({ s, design = tier(s), preview = false }) {
  const systemReduce = useReducedMotion(), reduced=systemReduce || nativeReduced,
    [flipped, setFlipped] = useState(false),
    ref = useRef(null),
    rx = useSpring(0, { stiffness: 240, damping: 25 }),
    ry = useSpring(0, { stiffness: 240, damping: 25 }),
    [glare, setGlare] = useState("50% 50%");
  function move(e) {
    if (reduced || !ref.current) return;
    const b = ref.current.getBoundingClientRect(),
      x = (e.clientX - b.left) / b.width,
      y = (e.clientY - b.top) / b.height;
    rx.set((0.5 - y) * 13);
    ry.set((x - 0.5) * 17);
    setGlare(x * 100 + "% " + y * 100 + "%");
  }
  return (
    <div
      className="card-perspective"
      ref={ref}
      onPointerMove={move}
      onPointerLeave={() => {
        rx.set(0);
        ry.set(0);
        setGlare("50% 50%");
      }}
    >
      <motion.div
        style={{ rotateX: rx, rotateY: ry, transformStyle: "preserve-3d" }}
      >
        <motion.button
          aria-label={
            flipped ? "Show fictional card front" : "Flip fictional card"
          }
          className={"credit-card " + design.tone}
          style={{ "--glare": glare, transformStyle: "preserve-3d" }}
          onClick={() => setFlipped((f) => !f)}
          animate={{ rotateY: flipped ? 180 : 0 }}
          transition={
            reduced
              ? { duration: 0 }
              : { type: "spring", stiffness: 220, damping: 25 }
          }
        >
          <div className="card-face front">
            <div className="card-top">
              <span className="card-brand">
                <Brand size={24} /> BUCK WORLD
              </span>
              <span className="card-tier">{design.name.toUpperCase()}</span>
            </div>
            <div className="card-lines" /><div className="card-orbit" aria-hidden="true"><Sparkles size={37}/></div>
            <div className="card-mid">
              <span>{preview ? "CHECKING LIMIT" : "VIRTUAL CHECKING"}</span>
              <Balance value={preview ? design.cap : s.checking} />
            </div>
            <div className="card-foot">
              <div>
                <div className="fake-chip">
                  <i />
                  <i />
                  <i />
                </div>
                <span>VIRTUAL • NOT PAYABLE</span>
              </div>
              <span>
                {OWNERS.join(" + ")}
                <ChevronRight size={14} />
              </span>
            </div>
          </div>
          <div className="card-face back">
            <div className="card-top">
              <span className="card-brand">
                <Brand size={24} /> BUCK WORLD
              </span>
              <span>FICTIONAL</span>
            </div>
            <div className="magstripe" />
            <div className="demo-details">
              <div>
                <small>DEMO CARD ID</small>
                <strong>BW • 0000 • WORLD</strong>
              </div>
              <div>
                <small>SECURITY</small>
                <strong>NONE</strong>
              </div>
            </div>
            <div className="card-foot">
              <span>{OWNERS.join(" + ")}</span>
              <span>NOT A PAYMENT CARD</span>
            </div>
          </div>
        </motion.button>
      </motion.div>
    </div>
  );
}
function Progress({ value, max }) {
  return (
    <div
      className="progress"
      role="progressbar"
      aria-valuenow={Math.min(value, max)}
      aria-valuemin={0}
      aria-valuemax={max}
      aria-label="Family Savings progress"
    >
      <motion.i
        initial={false}
        animate={{ width: Math.min(100, (100 * value) / max) + "%" }}
        transition={{ type: "spring", stiffness: 100, damping: 22 }}
      />
    </div>
  );
}
function Modal({ title, onClose, children, full = false }) {
  const ref = useRef(null);
  useEffect(() => {
    const previous = document.activeElement;
    ref.current?.focus();
    function key(e) {
      if (e.key === "Escape") onClose();
      if (e.key === "Tab" && ref.current) {
        const items = [
          ...ref.current.querySelectorAll(
            "button:not(:disabled),input:not(:disabled),select:not(:disabled),[tabindex='0']",
          ),
        ];
        if (!items.length) return;
        if (
          e.shiftKey &&
          (document.activeElement === items[0] ||
            document.activeElement === ref.current)
        ) {
          e.preventDefault();
          items.at(-1).focus();
        } else if (!e.shiftKey && document.activeElement === items.at(-1)) {
          e.preventDefault();
          items[0].focus();
        }
      }
    }
    document.addEventListener("keydown", key);
    return () => {
      document.removeEventListener("keydown", key);
      previous?.focus?.();
    };
  }, []);
  return (
    <motion.div
      className="modal-overlay"
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      onClick={onClose}
    >
      <motion.section
        ref={ref}
        tabIndex={-1}
        role="dialog"
        aria-modal="true"
        aria-label={title}
        className={"sheet " + (full ? "full" : "")}
        onClick={(e) => e.stopPropagation()}
        initial={{ y: 90, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        exit={{ y: 90, opacity: 0 }}
        transition={{ type: "spring", stiffness: 300, damping: 32 }}
      >
        <div className="sheet-head">
          <h2>{title}</h2>
          <button
            className="iconbtn"
            aria-label="Close dialog"
            onClick={onClose}
          >
            <X size={19} />
          </button>
        </div>
        {children}
      </motion.section>
    </motion.div>
  );
}
function Confetti() {
  return (
    <div className="confetti" aria-hidden="true">
      {Array.from({ length: 24 }, (_, i) => (
        <motion.i
          key={i}
          style={{
            background: ["#58ffac", "#f2c56b", "#f3f8f5", "#25dba1"][i % 4],
          }}
          initial={{ x: 0, y: 0, opacity: 1, rotate: 0 }}
          animate={{
            x: Math.cos(i * 2.4) * (70 + i * 4),
            y: Math.sin(i * 2.4) * 140 - 70,
            rotate: i * 80,
            opacity: 0,
          }}
          transition={{ duration: 0.85, delay: (i % 4) * 0.025 }}
        />
      ))}
    </div>
  );
}
function Swipe({ disabled, onConfirm }) {
  const track = useRef(),
    x = useMotionValue(0),
    [dragging, setDragging] = useState(false),
    done = useRef(false),
    gesture = useRef(null);
  return (
    <>
      <div ref={track} className={"swipe " + (disabled ? "off" : "")}>
        <span>
          {dragging ? "Release at the end" : "Swipe to lock savings"}{" "}
          <ChevronRight size={16} />
        </span>
        <motion.button
          className="swipe-thumb"
          aria-label="Confirm vault lock"
          disabled={disabled}
          style={{ x }}
          onPointerDown={(e) => {
            if (disabled || e.button !== 0 || !track.current) return;
            const travel = Math.max(0, track.current.clientWidth - 54);
            if (!travel) return;
            e.currentTarget.setPointerCapture(e.pointerId);
            gesture.current = { id: e.pointerId, start: e.clientX, travel };
            done.current = false;
            setDragging(true);
          }}
          onPointerMove={(e) => {
            const g = gesture.current;
            if (!g || g.id !== e.pointerId) return;
            x.set(Math.min(g.travel, Math.max(0, e.clientX - g.start)));
          }}
          onPointerUp={(e) => {
            const g = gesture.current;
            if (!g || g.id !== e.pointerId) return;
            gesture.current = null;
            setDragging(false);
            if (e.clientX - g.start >= g.travel * 0.87) {
              done.current = true;
              x.set(g.travel);
              onConfirm();
              setTimeout(() => x.set(0), 220);
            } else x.set(0);
          }}
          onPointerCancel={() => {
            gesture.current = null;
            setDragging(false);
            x.set(0);
          }}
          onClick={(e) => {
            if (!done.current && e.detail === 0) onConfirm();
            done.current = false;
          }}
        >
          <LockKeyhole size={21} />
        </motion.button>
      </div>
      <button className="textbtn" disabled={disabled} onClick={onConfirm}>
        Review and lock without swiping
      </button>
    </>
  );
}
function Numpad({ value, setValue, sound }) {
  return (
    <div className="numpad">
      {["1", "2", "3", "4", "5", "6", "7", "8", "9", "00", "0", "⌫"].map(
        (k) => (
          <motion.button
            key={k}
            whileTap={{ scale: 0.9 }}
            aria-label={k === "⌫" ? "Delete digit" : k}
            onClick={() => {
              playFx("click", sound);
              setValue((v) =>
                k === "⌫"
                  ? v.slice(0, -1)
                  : (v + k).replace(/^0+(?=\d)/, "").slice(0, 12),
              );
            }}
          >
            {k === "⌫" ? <Delete size={18} /> : k}
          </motion.button>
        ),
      )}
    </div>
  );
}
function AmountInput({ amount, setAmount, label = "Amount in virtual bucks" }) {
  return (
    <label className="amount-entry">
      {label}
      <div>
        <input
          aria-label={label}
          inputMode="numeric"
          pattern="[0-9]*"
          value={amount}
          placeholder="0"
          onChange={(e) =>
            setAmount(e.target.value.replace(/[^0-9]/g, "").slice(0, 12))
          }
        />
        <strong>VB</strong>
      </div>
    </label>
  );
}
function Activity({ s, onDetails }) {
  const [filter, setFilter] = useState("ALL");
  const visible = s.activity.filter(
    (a) => filter === "ALL" || a.source === filter,
  );
  return (
    <section className="activity">
      <div className="section-head">
        <h2>Recent activity</h2>
        <span>{s.activity.length} entries</span>
      </div>
      <div className="filter">
        {["ALL", "CASH", "CHECKING", "VAULT", "PENDING", "CONTACT"].map((f) => (
          <button
            key={f}
            className={f === filter ? "active" : ""}
            onClick={() => setFilter(f)}
          >
            {f === "CHECKING" ? "CHECK" : f}
          </button>
        ))}
      </div>
      {visible.length === 0 ? (
        <div className="empty">
          <Clock3 size={26} />
          <p>
            {s.activity.length
              ? "No entries match this filter."
              : "Your first move starts here."}
          </p>
          <small>Play a job or purchase in Transfer.</small>
        </div>
      ) : (
        <motion.div layout>
          {visible.map((a, i) => (
            <motion.button
              layout
              layoutId={"entry-" + a.id}
              className="entry"
              key={a.id}
              initial={{ opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: Math.min(i, 6) * 0.035 }}
              onClick={() => onDetails(a)}
            >
              <span className={"entry-icon " + a.kind}>
                {a.kind === "purchase" ? (
                  <ShoppingBag size={17} />
                ) : a.kind === "lock" ? (
                  <LockKeyhole size={17} />
                ) : (
                  <ArrowLeftRight size={17} />
                )}
              </span>
              <span className="entry-info">
                <b>{a.label}</b>
                <small>
                  {a.owner} · {a.source}
                </small>
              </span>
              <span className="entry-amount">
                {["purchase", "send"].includes(a.kind)
                  ? "−"
                  : a.kind === "request"
                    ? ""
                    : a.kind === "lock"
                      ? ""
                      : "+"}
                {fmt(a.amount)} <small>VB</small>
                <ChevronRight size={12} />
              </span>
            </motion.button>
          ))}
        </motion.div>
      )}
    </section>
  );
}
function MapView({ onSelect }) {
  return (
    <>
      <div className="section-head">
        <h1>City cashpoints</h1>
        <span>4 locations</span>
      </div>
      <p className="sub">Visit a fictional cashpoint to move Pocket Cash.</p>
      <div className="city-map">
        <svg
          viewBox="0 0 340 300"
          preserveAspectRatio="none"
          aria-hidden="true"
        >
          <defs>
            <pattern
              id="blocks"
              width="30"
              height="24"
              patternUnits="userSpaceOnUse"
            >
              <rect x="3" y="3" width="24" height="18" rx="3" fill="#dccfea" />
              <path
                d="M0 0H30V24"
                stroke="#c8badf"
                fill="none"
                strokeWidth="1"
              />
            </pattern>
          </defs>
          <rect width="340" height="300" fill="#cfe9ef" />
          <path
            d="M0 0H179L182 53 161 94 172 143 140 197 147 265 111 300H0Z"
            fill="url(#blocks)"
            stroke="#a69bc0"
          />
          <path
            d="M201 0H340V300H181L160 263 186 201 177 164 213 114 197 66Z"
            fill="url(#blocks)"
            stroke="#a69bc0"
          />
          <g stroke="#b6a9d1" fill="none" strokeWidth="8">
            <path d="M25 0V300M70 0V190L112 250V300M116 0V90L97 120H340M0 185H340M250 0V300M292 0V300M201 60H340" />
          </g>
          <g stroke="#fdf9ed" strokeWidth="2" strokeDasharray="5 6">
            <path d="M0 185H340M97 120H340M250 0V300" />
          </g>
          <path
            d="M181 0Q245 80 197 128T161 270"
            stroke="#a5d4e5"
            strokeWidth="8"
            fill="none"
            opacity=".6"
          />
          <text x="7" y="245" fill="#645483" fontSize="9" letterSpacing="1">
            SUNSET DOCKS
          </text>
          <text x="198" y="282" fill="#645483" fontSize="9">
            SEABRIGHT BAY
          </text>
        </svg>
        {ATMS.map((p) => (
          <button
            className="map-pin"
            key={p.id}
            style={{ left: p.x + "%", top: p.y + "%" }}
            onClick={() => onSelect(p)}
            aria-label={p.name}
          >
            <span />
            <Landmark size={18} />
          </button>
        ))}
      </div>
      <div className="locations">
        {ATMS.map((p) => (
          <button className="entry" key={p.id} onClick={() => onSelect(p)}>
            <span className="entry-icon">
              <Landmark size={18} />
            </span>
            <span className="entry-info">
              <b>{p.name}</b>
              <small>{p.area}</small>
            </span>
            <ChevronRight size={17} />
          </button>
        ))}
      </div>
    </>
  );
}
function App() {
  const seed = useRef(null);
  if (!seed.current) seed.current = initial();
  const [s, setS] = useState(seed.current.state),
    stateRef = useRef(s),
    [tab, setTab] = useState("Home"),
    [boot, setBoot] = useState(true),
    [toast, setToast] = useState(
      seed.current.recovered
        ? { text: "Invalid saved demo reset safely", bad: true, id: 0 }
        : null,
    ),
    [island, setIsland] = useState("Seabright online"),
    [modal, setModal] = useState(null),
    [amount, setAmount] = useState(""),
    [atmAmount, setAtmAmount] = useState(""),
    [mode, setMode] = useState("lock"),
    [merchant, setMerchant] = useState(MERCHANTS[0]),
    [showTier, setShowTier] = useState(null),
    [burst, setBurst] = useState(0),
    [shake, setShake] = useState(0),
    [persist, setPersist] = useState(!seed.current.disabled),
    [clock, setClock] = useState(new Date()),
    [openIsland, setOpenIsland] = useState(false);
  const systemReduce = useReducedMotion(), reduce=systemReduce || nativeReduced,
    currentTier = tier(s),
    level = tierIndex(s),
    buddyStage = s.vault>=100000?3:s.vault>=10000?2:s.vault>=5000?1:0,
    pending = pendingTotal(s),
    other = OWNERS.find((n) => n !== s.owner),
    n = Number(amount),
    scroller = useRef(null),
    serial = useRef(0);
  useEffect(() => {
    const t = setTimeout(() => setBoot(false), reduce ? 0 : 1200);
    return () => clearTimeout(t);
  }, [reduce]);
  useEffect(() => {
    let t = setInterval(() => setClock(new Date()), 30000);
    return () => clearInterval(t);
  }, []);
  useEffect(() => {
    try {
      if (window.BuckNative) window.BuckNative.save(JSON.stringify(s));
      else localStorage.setItem(KEY, JSON.stringify(s));
      setPersist(true);
    } catch {
      setPersist(false);
    }
  }, [s]);
  useEffect(() => {
    if (!toast) return;
    let t = setTimeout(() => setToast(null), 3300);
    return () => clearTimeout(t);
  }, [toast]);
  useEffect(() => {
    scroller.current?.scrollTo({ top: 0, behavior: "instant" });
  }, [tab]);
  useEffect(() => {
    if (!openIsland) return;
    const timer = setTimeout(() => setOpenIsland(false), 4000);
    return () => clearTimeout(timer);
  }, [openIsland, island]);
  function notify(text, bad = false) {
    setToast({ text, bad, id: ++serial.current });
    setIsland(text);
    setOpenIsland(true);
  }
  function action(a) {
    const r = transition(stateRef.current, a);
    playFx(r.fx, a.type === "sound" ? a.value : stateRef.current.sound);
    if (!r.ok) {
      setShake((x) => x + 1);
      notify(r.message, true);
      return false;
    }
    stateRef.current = r.state;
    setS(r.state);
    if (r.message) notify(r.message);
    if (["claim", "lock", "income", "deposit", "withdraw"].includes(a.type))
      setBurst((x) => x + 1);
    if (r.upgraded) {
      setShowTier(tier(r.state));
      setModal(null);
    }
    return true;
  }
  const go = (t) => {
    playFx("click", s.sound);
    setTab(t);
  };
  const changeAmount = (v) => setAmount(String(v));
  const requestLock = () => {
    if (Number.isSafeInteger(n) && n > 0) setModal({ type: "lock", amount: n });
    else notify("Enter a positive amount", true);
  };
  function reset() {
    const next = fresh();
    stateRef.current = next;
    setS(next);
    setTab("Home");
    setAmount("");
    setModal(null);
    setShowTier(null);
    setIsland("Demo account reset");
    notify("Demo account reset");
    setBurst(0);
  }
  const heading = (title, Icon, sub) => (
    <div className="page-title">
      <div>
        <span className="kicker">SEABRIGHT CITY</span>
        <h1>{title}</h1>
        {sub && <p className="sub">{sub}</p>}
      </div>
      <div className="heading-icon">
        <Icon size={24} />
      </div>
    </div>
  );
  const jumpTransfer = (m) => {
    setMode(m);
    setAmount("");
    go("Transfer");
  };
  return (
    <MotionConfig reducedMotion={nativeReduced?"always":"user"}>
      <main className={"stage"+(nativeShell?" native-shell":"")}>
        <div className="ambient" />
        <div className="phone">
          <div className="status">
            <span>
              {clock.toLocaleTimeString([], {
                hour: "numeric",
                minute: "2-digit",
              })}
            </span>
            <motion.button
              aria-label="Demo Dynamic Island status"
              className={"island " + (openIsland ? "expanded" : "")}
              layout
              onClick={() => setOpenIsland((v) => !v)}
            >
              <span className="island-led" />
              <AnimatePresence mode="wait">
                {openIsland && (
                  <motion.span
                    key={island}
                    initial={{ opacity: 0 }}
                    animate={{ opacity: 1 }}
                    exit={{ opacity: 0 }}
                  >
                    {island}
                  </motion.span>
                )}
              </AnimatePresence>
            </motion.button>
            <span className="status-right">
              <Signal size={14} />
              5G <BatteryFull size={20} />
            </span>
          </div>
          <header className="topbar">
            <div className="brand">
              <Brand />
              <div>
                <b>BUCK WORLD</b>
                <span>SEABRIGHT WALLET</span>
              </div>
            </div>
            <div className="top-actions">
              <button
                className="iconbtn"
                title={s.sound ? "Mute sound" : "Enable sound"}
                aria-label={s.sound ? "Mute sound" : "Enable sound"}
                aria-pressed={s.sound}
                onClick={() => action({ type: "sound", value: !s.sound })}
              >
                {s.sound ? <Volume2 size={19} /> : <VolumeX size={19} />}
              </button>
              <button
                className="iconbtn"
                title="Reset demo"
                aria-label="Reset demo"
                onClick={() => setModal({ type: "reset" })}
              >
                <RotateCcw size={17} />
              </button>
            </div>
          </header>
          <div className="demo-strip">
            <span>
              <ShieldCheck size={12} /> FICTIONAL GAME • NO REAL MONEY
            </span>
            <button
              onClick={() => setModal({ type: "debug" })}
              aria-label="Story chapter and debug"
            >
              <Menu size={16} />
            </button>
          </div>
          {!persist && (
            <div className="warning">
              Storage unavailable: this session will not persist.
            </div>
          )}
          <div className="viewport" ref={scroller}>
            <AnimatePresence mode="wait" initial={false}>
              <motion.div
                className="page"
                key={tab}
                initial={{ opacity: 0, x: 16 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: -16 }}
                transition={{ duration: 0.19 }}
              >
                {tab === "Home" && (
                  <>
                    {heading(
                      "Your city wallet",
                      Wallet,
                      "Checking, cash and your family goal.",
                    )}
                    <motion.div
                      key={"shake-" + shake}
                      animate={{
                        x: shake && !reduce ? [0, -6, 6, -4, 4, 0] : 0,
                      }}
                      transition={{ duration: 0.28 }}
                    >
                      <Card s={s} />
                    </motion.div>
                    <button className="cash-strip" onClick={()=>go("ATM Map")}>
                      <span className="cash-symbol"><Wallet size={20}/></span><span><strong>Pocket Cash</strong><small>{fmt(POCKET_CAP)} VB cap</small></span>
                      <Balance value={s.cash} small/><ChevronRight size={17}/>
                    </button>
                    <section className="panel vault-panel">
                      <div className="section-head"><h2><LockKeyhole size={17}/> Family Savings</h2><span className="tier-pill">{currentTier.name}</span></div>
                      <SavingsBuddy stage={buddyStage} reactTo={s.vault}/>
                      <div className="goal-balance"><Balance value={s.vault}/><span>{money(Math.max(0,currentTier.goal-s.vault))} to next goal</span></div>
                      <Progress value={s.vault} max={currentTier.goal}/>
                      <div className="spread muted"><span>Locked savings</span><span>{money(currentTier.goal)} goal</span></div>
                      <button className="primary fullwidth" onClick={() => jumpTransfer("lock")}><LockKeyhole size={17}/> Lock savings <ArrowRight size={16}/></button>
                    </section>
                    {s.requests.length>0&&<button className="request-banner" onClick={()=>go("Transfer")}><span><ArrowDownLeft size={17}/> {s.requests.length} local payment request{s.requests.length===1?"":"s"}</span><ChevronRight size={18}/></button>}
                    {pending > 0 && (
                      <section className="pending panel">
                        <div className="section-head">
                          <h2>
                            <Clock3 size={17} /> Pending payouts
                          </h2>
                          <span>{s.pending.length}</span>
                        </div>
                        <Balance value={pending} />
                        <p>
                          {room(s)
                            ? money(room(s)) + " checking space available"
                            : "Checking is full. Spend or unlock a tier."}
                        </p>
                        <button
                          className="primary fullwidth"
                          disabled={!room(s)}
                          onClick={() => action({ type: "claim" })}
                        >
                          Claim available <ArrowDownLeft size={17} />
                        </button>
                      </section>
                    )}
                    <div className="quick">
                      <button onClick={() => jumpTransfer("send")}>
                        <ArrowUpRight size={21} />
                        <span>Send</span>
                      </button>
                      <button onClick={() => jumpTransfer("request")}>
                        <ArrowDownLeft size={21} />
                        <span>Request</span>
                      </button>
                      <button onClick={() => jumpTransfer("income")}>
                        <Coins size={21} />
                        <span>Play job</span>
                      </button>
                      <button onClick={() => go("ATM Map")}>
                        <Landmark size={21} />
                        <span>ATM</span>
                      </button>
                    </div>
                    <Activity
                      s={s}
                      onDetails={(a) => setModal({ type: "entry", entry: a })}
                    />
                  </>
                )}
                {tab === "Transfer" && (
                  <>
                    {heading(
                      "Make a move",
                      ArrowLeftRight,
                      "All transfers are local game actions.",
                    )}
                    <div className="owner-switch panel">
                      <span>Playing as</span>
                      <div>
                        {OWNERS.map((o) => (
                          <button
                            className={s.owner === o ? "active" : ""}
                            key={o}
                            onClick={() => action({ type: "owner", owner: o })}
                          >
                            {o}
                          </button>
                        ))}
                      </div>
                    </div>
                    <div className="mode-grid">
                      {[
                        ["lock", "Vault", LockKeyhole],
                        ["send", "Send", ArrowUpRight],
                        ["request", "Request", ArrowDownLeft],
                        ["purchase", "Purchase", ShoppingBag],
                        ["income", "Job payout", Coins],
                      ].map(([m, l, I]) => (
                        <button
                          className={mode === m ? "active" : ""}
                          key={m}
                          onClick={() => {
                            setMode(m);
                            setAmount("");
                          }}
                        >
                          <I size={17} />
                          {l}
                        </button>
                      ))}
                    </div>
                    <motion.section
                      className="panel transfer-panel"
                      key={"transfer-" + shake}
                      animate={{ x: shake && !reduce ? [0, -5, 5, 0] : 0 }}
                    >
                      <div className="section-head">
                        <h2>
                          {
                            {
                              lock: "Lock Family Savings",
                              send: "Send to " + other,
                              request: "Request from " + other,
                              purchase: "Simulate a purchase",
                              income: "Simulate job payout",
                            }[mode]
                          }
                        </h2>
                      </div>
                      <p className="muted">
                        {mode === "purchase"
                          ? "Under 1,000 VB uses Pocket Cash; 1,000+ uses Checking."
                          : mode === "income"
                            ? "Overflow goes to Pending Payouts."
                            : mode === "lock"
                              ? "Permanent fictional vault deposit. No withdrawals."
                              : mode === "request"
                                ? "No funds move until you simulate a response."
                                : "Transfer from the shared demo Checking to the other co-owner."}
                      </p>
                      {mode === "purchase" && (
                        <label className="select-label">
                          Merchant
                          <select
                            value={merchant}
                            onChange={(e) => setMerchant(e.target.value)}
                          >
                            {MERCHANTS.map((m) => (
                              <option key={m}>{m}</option>
                            ))}
                          </select>
                        </label>
                      )}
                      {["send", "request"].includes(mode) && (
                        <p className="muted">
                          {other}'s fictional side balance:{" "}
                          {money(s.contacts[other])}
                        </p>
                      )}
                      <AmountInput amount={amount} setAmount={setAmount} />
                      <div className="presets">
                        {(mode === "income"
                          ? [1000, 15000, 100000, 500000]
                          : [250, 999, 1000, 5000]
                        ).map((v) => (
                          <button key={v} onClick={() => changeAmount(v)}>
                            {fmt(v)}
                          </button>
                        ))}
                      </div>
                      <Numpad
                        value={amount}
                        setValue={setAmount}
                        sound={s.sound}
                      />
                      {mode === "lock" ? (
                        <Swipe
                          disabled={
                            !Number.isSafeInteger(n) || n <= 0 || n > s.checking
                          }
                          onConfirm={requestLock}
                        />
                      ) : (
                        <button
                          className="primary fullwidth"
                          disabled={!Number.isSafeInteger(n) || n <= 0}
                          onClick={() => {
                            if (
                              action({
                                type: mode,
                                amount: n,
                                contact: other,
                                merchant,
                              })
                            )
                              setAmount("");
                          }}
                        >
                          {mode === "purchase"
                            ? "Buy with " +
                              (n < 1000 ? "Pocket Cash" : "Checking")
                            : mode === "income"
                              ? "Receive fictional payout"
                              : mode === "send"
                                ? "Send fictional VB"
                                : "Create local request"}
                          <ArrowRight size={17} />
                        </button>
                      )}
                    </motion.section>
                    {s.requests.length > 0 && (
                      <section className="panel">
                        <h2>Local requests</h2>
                        {s.requests.map((r) => (
                          <div className="request" key={r.id}>
                            <span>
                              {r.contact} · {money(r.amount)}
                            </span>
                            <button
                              className="secondary"
                              onClick={() =>
                                action({ type: "accept", id: r.id })
                              }
                            >
                              Simulate response
                            </button>
                          </div>
                        ))}
                      </section>
                    )}
                    <div className="muted center">
                      Checking: {money(s.checking)} · Cash: {money(s.cash)}
                    </div>
                  </>
                )}
                {tab === "ATM Map" && (
                  <>
                    <MapView
                      onSelect={(p) => {
                        setAtmAmount("");
                        setModal({ type: "atm", atm: p });
                        setIsland("Visiting " + p.name);
                      }}
                    />
                    <div className="panel cash-summary">
                      <div>
                        <span>Pocket Cash</span>
                        <Balance value={s.cash} small />
                      </div>
                      <div>
                        <span>Checking room</span>
                        <Balance value={room(s)} small />
                      </div>
                    </div>
                  </>
                )}
                {tab === "Tiers" && (
                  <>
                    {heading(
                      "Your next chapter",
                      Layers3,
                      "Save fictional credits to unlock bigger limits.",
                    )}
                    <div className="panel tier-current">
                      <div
                        className="ring"
                        style={{
                          "--percent":
                            Math.min(100, (s.vault / currentTier.goal) * 100) +
                            "%",
                        }}
                      >
                        <span>
                          {Math.min(
                            100,
                            Math.floor((s.vault / currentTier.goal) * 100),
                          )}
                          %
                        </span>
                      </div>
                      <div>
                        <span className="kicker">ACTIVE TIER</span>
                        <h2>{currentTier.name}</h2>
                        <p>Checking limit {money(currentTier.cap)}</p>
                      </div>
                    </div>
                    <div
                      className="tier-carousel"
                      aria-label="Swipe to browse tiers"
                    >
                      {TIERS.map((t, i) => (
                        <article key={t.name} className="tier-slide">
                          <Card s={s} design={t} preview />
                          <div className="panel tier-info">
                            <div className="section-head">
                              <h2>{t.name}</h2>
                              <span
                                className={
                                  "badge " + (i <= level ? "unlocked" : "")
                                }
                              >
                                {i === level
                                  ? "ACTIVE"
                                  : i < level
                                    ? "UNLOCKED"
                                    : "LOCKED"}
                              </span>
                            </div>
                            <p>{t.perk}</p>
                            <Progress value={s.vault} max={t.goal} />
                            <div className="spread muted">
                              <span>Goal {money(t.goal)}</span>
                              <span>
                                {i === 0
                                  ? "Starting tier"
                                  : "Unlock at " + fmt(t.unlock) + " VB"}
                              </span>
                            </div>
                          </div>
                        </article>
                      ))}
                    </div>
                    <div className="carousel-help">
                      <ChevronLeft size={16} /> Swipe cards horizontally{" "}
                      <ChevronRight size={16} />
                    </div>
                    <section className="panel">
                      <h2>Progression</h2>
                      {TIERS.map((t, i) => (
                        <div className="tier-row" key={t.name}>
                          <span className={"tier-dot " + t.tone} />
                          <span>
                            <b>{t.name}</b>
                            <small>{money(t.cap)} limit</small>
                          </span>
                          {i <= level ? (
                            <Check size={17} />
                          ) : (
                            <LockKeyhole size={16} />
                          )}
                        </div>
                      ))}
                      <button
                        className="primary fullwidth"
                        onClick={() => jumpTransfer("lock")}
                      >
                        <LockKeyhole size={17} /> Build your family goal
                      </button>
                    </section>
                  </>
                )}
              </motion.div>
            </AnimatePresence>
          </div>
          <nav className="bottom-nav" aria-label="Main navigation">
            {tabs.map(([t, I]) => (
              <button
                key={t}
                aria-current={tab === t ? "page" : undefined}
                onClick={() => go(t)}
              >
                {tab === t && (
                  <motion.span
                    layoutId="nav-pill"
                    className="nav-pill"
                    transition={{ type: "spring", stiffness: 360, damping: 33 }}
                  />
                )}
                <I size={21} />
                <span>{t}</span>
              </button>
            ))}
          </nav>
          <div className="home-indicator" />
          <AnimatePresence>
            {toast && (
              <motion.div
                className={"toast " + (toast.bad ? "bad" : "")}
                key={toast.id}
                role={toast.bad ? "alert" : "status"}
                initial={{ opacity: 0, y: 14 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: 12 }}
              >
                {toast.bad ? <Info size={19} /> : <Check size={19} />}
                <span>{toast.text}</span>
                <button
                  aria-label="Dismiss notification"
                  onClick={() => setToast(null)}
                >
                  <X size={15} />
                </button>
              </motion.div>
            )}
          </AnimatePresence>
          {!reduce && burst > 0 && <Confetti key={burst} />}
          <AnimatePresence>
            {modal && (
              <Modal
                key={modal.type}
                title={
                  modal.type === "atm"
                    ? modal.atm.name
                    : modal.type === "lock"
                      ? "Seal the vault?"
                      : modal.type === "reset"
                        ? "Reset demo account?"
                        : modal.type === "entry"
                          ? "Activity details"
                          : "Story chapter / debug"
                }
                onClose={() => setModal(null)}
              >
                {modal.type === "lock" && (
                  <>
                    <SavingsBuddy stage={buddyStage} reactTo={modal.amount}/>
                    <h3 className="center big">{money(modal.amount)}</h3>
                    <p>
                      This amount will be permanently locked into your fictional
                      Family Savings. It cannot be spent or withdrawn.
                    </p>
                    <button
                      className="primary fullwidth"
                      onClick={() => {
                        if (
                          action({
                            type: "lock",
                            amount: modal.amount,
                            confirmed: true,
                          })
                        ) {
                          setModal(null);
                          setAmount("");
                        }
                      }}
                    >
                      <LockKeyhole size={17} /> Confirm irreversible lock
                    </button>
                    <button className="textbtn" onClick={() => setModal(null)}>
                      Cancel
                    </button>
                  </>
                )}
                {modal.type === "reset" && (
                  <>
                    <p>
                      Reset your fictional cash, checking, savings, story
                      chapters, contacts and activity on this browser. This does
                      not touch your native app or real records.
                    </p>
                    <button className="danger fullwidth" onClick={reset}>
                      Reset fictional demo
                    </button>
                    <button className="textbtn" onClick={() => setModal(null)}>
                      Keep my progress
                    </button>
                  </>
                )}
                {modal.type === "atm" && (
                  <>
                    <div className="atm-machine">
                      <Landmark size={30} />
                      <motion.div
                        className="cash-slot"
                        initial={{ scaleX: 0.5 }}
                        animate={{ scaleX: 1 }}
                      >
                        <span />
                      </motion.div>
                      <small>{modal.atm.area} • FICTIONAL CASHPOINT</small>
                    </div>
                    <div className="spread muted">
                      <span>Cash {money(s.cash)}</span>
                      <span>Room {money(room(s))}</span>
                    </div>
                    <AmountInput
                      label="ATM amount"
                      amount={atmAmount}
                      setAmount={setAtmAmount}
                    />
                    <div className="presets">
                      {[500, 1000, 5000].map((v) => (
                        <button key={v} onClick={() => setAtmAmount(String(v))}>
                          {fmt(v)}
                        </button>
                      ))}
                    </div>
                    <button
                      className="primary fullwidth"
                      onClick={() => {
                        if (
                          action({
                            type: "deposit",
                            atm: modal.atm.id,
                            amount: Number(atmAmount),
                          })
                        )
                          setAtmAmount("");
                      }}
                    >
                      <ArrowDownLeft size={17} /> Deposit Pocket Cash
                    </button>
                    <button
                      className="secondary fullwidth"
                      onClick={() => {
                        if (
                          action({
                            type: "withdraw",
                            atm: modal.atm.id,
                            amount: Number(atmAmount),
                          })
                        )
                          setAtmAmount("");
                      }}
                    >
                      <ArrowUpRight size={17} /> Withdraw to Pocket Cash
                    </button>
                  </>
                )}
                {modal.type === "entry" && (
                  <motion.div layoutId={"entry-" + modal.entry.id}>
                    <h3 className="big">{money(modal.entry.amount)}</h3>
                    <p>{modal.entry.label}</p>
                    <dl className="details">
                      <dt>Type</dt>
                      <dd>{labels[modal.entry.kind]}</dd>
                      <dt>Source</dt>
                      <dd>{modal.entry.source}</dd>
                      <dt>Co-owner</dt>
                      <dd>{modal.entry.owner}</dd>
                      <dt>Recorded</dt>
                      <dd>{new Date(modal.entry.at).toLocaleString()}</dd>
                    </dl>
                    <p className="muted">
                      Local fictional activity only. Not a real transaction or
                      receipt.
                    </p>
                  </motion.div>
                )}
                {modal.type === "debug" && (
                  <>
                    <p>
                      Testing only. Unlock a higher story chapter without
                      spending down savings. Reset the demo to return to Base.
                    </p>
                    {TIERS.map((t, i) => (
                      <button
                        className="entry"
                        key={t.name}
                        disabled={i <= level}
                        onClick={() => {
                          action({ type: "story", level: i });
                          setModal(null);
                        }}
                      >
                        <span className="entry-info">
                          <b>{t.name}</b>
                          <small>{money(t.cap)} limit</small>
                        </span>
                        {i <= level ? (
                          <Check size={18} />
                        ) : (
                          <ChevronRight size={18} />
                        )}
                      </button>
                    ))}
                    <button
                      className="secondary fullwidth"
                      onClick={() => {
                        action({ type: "income", amount: 1000000 });
                        setModal(null);
                      }}
                    >
                      <Coins size={17} /> Simulate 1,000,000 VB payout
                    </button>
                  </>
                )}
              </Modal>
            )}
          </AnimatePresence>
          <AnimatePresence>
            {showTier && (
              <Modal
                full
                title="Chapter unlocked"
                onClose={() => setShowTier(null)}
              >
                <div className="celebrate">
                  <motion.div
                    initial={{ scale: 0.7, rotate: -10 }}
                    animate={{ scale: 1, rotate: 0 }}
                    transition={{ type: "spring", bounce: 0.5 }}
                  >
                    <Sparkles size={62} />
                  </motion.div>
                  <SavingsBuddy stage={Math.min(3,TIERS.indexOf(showTier))} reactTo={s.vault}/><span className="kicker">NEW TIER</span>
                  <h2>{showTier.name}</h2>
                  <p>Checking limit increased to</p>
                  <strong>{money(showTier.cap)}</strong>
                  <p>{showTier.perk}</p>
                  <button
                    className="primary fullwidth"
                    onClick={() => {
                      setShowTier(null);
                      go("Tiers");
                    }}
                  >
                    View your tiers <ArrowRight size={17} />
                  </button>
                </div>
              </Modal>
            )}
          </AnimatePresence>
          <AnimatePresence>
            {boot && (
              <motion.div
                className="boot"
                initial={{ opacity: 1 }}
                exit={{ opacity: 0, y: -24 }}
                transition={{ duration: 0.26 }}
              >
                <motion.div
                  initial={{ scale: 0.65, opacity: 0 }}
                  animate={{ scale: 1, opacity: 1 }}
                  transition={{ type: "spring", stiffness: 220, damping: 15 }}
                >
                  <Brand size={80} />
                </motion.div>
                <strong>BUCK WORLD</strong>
                <small>SEABRIGHT WALLET</small>
                <button className="textbtn" onClick={() => setBoot(false)}>
                  Skip animation
                </button>
              </motion.div>
            )}
          </AnimatePresence>
        </div>
      </main>
    </MotionConfig>
  );
}
createRoot(document.getElementById("root")).render(<App />);

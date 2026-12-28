let context;
export function playFx(kind, enabled) {
  if (!enabled) return;
  try {
    context ??= new (window.AudioContext || window.webkitAudioContext)();
    if (context.state === "suspended") context.resume().catch(() => {});
    const t = context.currentTime;
    function tone(f, d, offset = 0, type = "sine", volume = 0.035, end = f) {
      const o = context.createOscillator(),
        g = context.createGain(),
        start = t + offset;
      o.type = type;
      o.frequency.setValueAtTime(f, start);
      o.frequency.exponentialRampToValueAtTime(end, start + d);
      g.gain.setValueAtTime(0.0001, start);
      g.gain.exponentialRampToValueAtTime(volume, start + 0.008);
      g.gain.exponentialRampToValueAtTime(0.0001, start + d);
      o.connect(g);
      g.connect(context.destination);
      o.start(start);
      o.stop(start + d + 0.01);
    }
    if (kind === "error") tone(108, 0.15, 0, "triangle", 0.045, 72);
    else if (kind === "coin") {
      tone(810, 0.12);
      tone(1180, 0.15, 0.055);
    } else if (kind === "vault") {
      tone(115, 0.15, 0, "triangle", 0.075, 45);
      tone(520, 0.045, 0.14, "square", 0.018);
      tone(740, 0.15, 0.2);
    } else if (kind === "tier") {
      [523, 659, 784, 1047].forEach((f, i) =>
        tone(f, 0.27, i * 0.07, "sine", 0.028),
      );
    } else tone(490, 0.045, 0, "triangle", 0.024, 340);
  } catch {
    /* Audio unavailable: visual feedback still works */
  }
}

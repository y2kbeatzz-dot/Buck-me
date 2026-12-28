import { chromium } from "playwright";
import { spawn } from "node:child_process";
import assert from "node:assert/strict";
import { mkdir } from "node:fs/promises";
const server = spawn(
  process.execPath,
  [
    "node_modules/vite/bin/vite.js",
    "preview",
    "--host",
    "127.0.0.1",
    "--port",
    "4177",
    "--strictPort",
  ],
  { stdio: "inherit" },
);
let browser;
try {
  for (let n = 0; n < 30; n++) {
    try {
      if ((await fetch("http://127.0.0.1:4177")).ok) break;
    } catch {}
    if (n === 29) throw Error("Preview failed to start");
    await new Promise((r) => setTimeout(r, 300));
  }
  browser = await chromium.launch({
    headless: true,
    executablePath: process.env.BUCK_CHROMIUM || undefined,
    args: ["--no-sandbox", "--disable-dev-shm-usage"],
  });
  const page = await browser.newPage({
    viewport: { width: 390, height: 844 },
    reducedMotion: "reduce",
  });
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  const button = (name) => page.getByRole("button", { name, exact: true });
  const navigate = async (name) => {
    await page
      .getByRole("navigation")
      .getByRole("button", { name, exact: true })
      .click();
  };
  const read = () =>
    page.evaluate(() =>
      JSON.parse(localStorage.getItem("buck-world-web-wallet-v1")),
    );
  const poll = async (assertFn) => {
    for (let i = 0; i < 30; i++) {
      try {
        assertFn(await read());
        return;
      } catch (e) {
        if (i === 29) throw e;
        await page.waitForTimeout(100);
      }
    }
  };
  await page.goto("http://127.0.0.1:4177");
  await page.getByRole("heading", { name: "Your city wallet" }).waitFor();
  await button("Flip fictional card").click();
  await button("Show fictional card front").click();
  await page.locator(".viewport").evaluate((e) => (e.scrollTop = 0));
  await page.waitForTimeout(350);
  await mkdir("test-results", { recursive: true });
  await page.screenshot({ path: "test-results/home.png" });
  await navigate("Transfer");
  await button("Purchase").click();
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("999");
  await button("Buy with Pocket Cash").click();
  await poll((s) => assert.equal(s.cash, 501));
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("1000");
  await button("Buy with Checking").click();
  await poll((s) => assert.equal(s.checking, 1400));
  await button("Job payout").click();
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("20000");
  await button("Receive fictional payout").click();
  await poll((s) => {
    assert.equal(s.checking, 15000);
    assert.equal(s.pending[0].amount, 6400);
  });
  await button("Vault").click();
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("4900");
  await button("Review and lock without swiping").click();
  await button("Confirm irreversible lock").click();
  await poll((s) => assert.equal(s.vault, 5000));
  await button("View your tiers").click();
  await page.getByRole("heading", { name: "Your next chapter" }).waitFor();
  await navigate("Home");
  await button("Claim available").click();
  await poll((s) => {
    assert.equal(s.pending.length, 0);
    assert.equal(s.checking, 16500);
  });
  await navigate("ATM Map");
  await button("Sunset cashpoint").click();
  await page.getByRole("textbox", { name: "ATM amount" }).fill("500");
  await button("Withdraw to Pocket Cash").click();
  await poll((s) => assert.equal(s.cash, 1001));
  await page.getByRole("textbox", { name: "ATM amount" }).fill("200");
  await button("Deposit Pocket Cash").click();
  await poll((s) => assert.equal(s.cash, 801));
  await button("Close dialog").click();
  await page.getByRole("dialog").waitFor({ state: "hidden" });
  await page.waitForTimeout(350);
  await page.locator(".viewport").evaluate((e) => (e.scrollTop = 0));
  await page.screenshot({ path: "test-results/atm.png" });
  await page.reload();
  await page.getByRole("heading", { name: "Your city wallet" }).waitFor();
  await poll((s) => assert.equal(s.vault, 5000));
  await navigate("Transfer");
  await button("Request").click();
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("100");
  await button("Create local request").click();
  await poll((s) => assert.equal(s.requests.length, 1));
  await button("Simulate response").click();
  await poll((s) => assert.equal(s.requests.length, 0));
  await button("Reset demo").click();
  await button("Reset fictional demo").click();
  await poll((s) => {
    assert.equal(s.cash, 1500);
    assert.equal(s.vault, 100);
  });
  await page.getByRole("dialog").waitFor({ state: "hidden" });
  await page.getByRole("heading", { name: "Your city wallet" }).waitFor();
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.waitForTimeout(500);
  await page.locator(".viewport").evaluate((e) => (e.scrollTop = 0));
  await page.screenshot({ path: "test-results/desktop.png" });
  const rect = await page.locator(".phone").boundingBox();
  assert.ok(rect.width <= 400 && rect.x > 0);
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await navigate("Transfer");
  await button("Vault").click();
  await page
    .getByRole("textbox", { name: "Amount in virtual bucks" })
    .fill("500");
  const thumb = button("Confirm vault lock");
  await thumb.evaluate((el) => el.scrollIntoView({ block: "center", behavior: "instant" }));
  await page.waitForTimeout(500); // Let the animated tab and scroll settle before pointer input.
  await page.waitForFunction(() => {
    const el = document.querySelector(".swipe-thumb");
    if (!el || el.disabled) return false;
    const r = el.getBoundingClientRect();
    return el.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2));
  });
  await page.screenshot({ path: "test-results/swipe-ready.png" });
  const handle = await thumb.boundingBox();
  const track = await page.locator(".swipe").boundingBox();
  await page.mouse.move(
    handle.x + handle.width / 2,
    handle.y + handle.height / 2,
  );
  await page.mouse.down();
  await page.getByText("Release at the end", { exact: true }).waitFor({ timeout: 3000 });
  await page.mouse.move(
    track.x + track.width - 13,
    handle.y + handle.height / 2,
    { steps: 16 },
  );
  await page.mouse.up();
  await button("Confirm irreversible lock").click();
  await poll((s) => assert.equal(s.vault, 600));
  assert.deepEqual(errors, []);
  console.log(
    "Browser flows passed: card flip, exact purchase threshold, payout, vault tier, claim, ATM, persistence, local request, reset, desktop size and real pointer swipe.",
  );
} finally {
  await browser?.close();
  server.kill();
}

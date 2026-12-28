import { chromium } from "playwright";
import { pathToFileURL } from "node:url";
import path from "node:path";
import assert from "node:assert/strict";
import { mkdir } from "node:fs/promises";
const browser=await chromium.launch({headless:true,executablePath:process.env.BUCK_CHROMIUM||undefined,args:["--no-sandbox","--disable-dev-shm-usage"]});
try {
  let saved=null;
  const page=await browser.newPage({viewport:{width:390,height:790},reducedMotion:"reduce"});
  const errors=[],requests=[];
  page.on("pageerror",e=>errors.push(e.message));
  page.on("request",r=>requests.push(r.url()));
  await page.exposeFunction("nativeSave",text=>{saved=JSON.parse(text)});
  await page.addInitScript(()=>{window.BuckNative={initial:null,reduceMotion:true,save:text=>window.nativeSave(text)};});
  const url=pathToFileURL(path.resolve("../NativeWeb/WorldWallet/index.html")).href;
  await page.goto(url);
  await page.getByRole("heading",{name:"Your city wallet"}).waitFor();
  assert.equal(await page.locator(".status").isVisible(),false);
  assert.ok(await page.locator(".buddy-scene img").evaluate(img=>img.complete&&img.naturalWidth>0));
  await mkdir("test-results",{recursive:true});
  await page.screenshot({path:"test-results/native-home.png"});
  await page.getByRole("navigation").getByRole("button",{name:"Transfer",exact:true}).click();
  await page.getByRole("button",{name:"Purchase",exact:true}).click();
  await page.getByRole("textbox",{name:"Amount in virtual bucks"}).fill("999");
  await page.getByRole("button",{name:"Buy with Pocket Cash",exact:true}).click();
  for(let i=0;i<30&&saved?.cash!==501;i++)await page.waitForTimeout(100);
  assert.equal(saved.cash,501);
  assert.deepEqual(errors,[]);
  assert.equal(requests.some(r=>/^https?:/.test(r)),false);
  // Recreate the WebView with a mocked native persistence value.
  const restored=await browser.newPage({viewport:{width:390,height:790},reducedMotion:"reduce"});
  await restored.addInitScript(state=>{window.BuckNative={initial:JSON.stringify(state),reduceMotion:true,save:()=>{}}},saved);
  await restored.goto(url);await restored.getByRole("heading",{name:"Your city wallet"}).waitFor();
  assert.equal(await restored.locator(".cash-strip .balance").getAttribute("aria-label"),"501 VB");
  console.log("Offline file bundle passed: native shell, Pip artwork, purchase, bridge persistence, no network requests and restored state.");
} finally {await browser.close()}

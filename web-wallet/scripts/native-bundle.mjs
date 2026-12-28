// Package the production web wallet as a single offline native resource.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
const base = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const dist = path.join(base, "dist");
const output = path.resolve(base, "../NativeWeb/WorldWallet");
let html = fs.readFileSync(path.join(dist, "index.html"), "utf8");
const scripts = [...html.matchAll(/<script[^>]+src="([^"]+)"[^>]*><\/script>/g)];
const links = [...html.matchAll(/<link[^>]+rel="stylesheet"[^>]+href="([^"]+)"[^>]*>/g)];
if (scripts.length !== 1 || links.length !== 1) throw new Error("Expected one JS and one CSS entry");
function readAsset(url) {
  const file = path.resolve(dist, url);
  if (!file.startsWith(dist + path.sep)) throw new Error("Asset escapes dist");
  return fs.readFileSync(file, "utf8");
}
const js = readAsset(scripts[0][1]);
const css = readAsset(links[0][1]);
html = html.replace(scripts[0][0], () => "<script type=\"module\">" + js.replace(/<\/script/gi,"<\\/script") + "</script>");
html = html.replace(links[0][0], () => "<style>" + css.replace(/<\/style/gi,"<\\/style") + "</style>");
html = html.replace("<head>", '<head><meta http-equiv="Content-Security-Policy" content="default-src \'none\'; script-src \'unsafe-inline\'; style-src \'unsafe-inline\'; img-src data:; font-src data:; media-src data:; connect-src \'none\'; base-uri \'none\'; form-action \'none\'; frame-src \'none\';">');
if (/<script[^>]+src=|<link[^>]+rel="stylesheet"/i.test(html)) throw new Error("External executable resource remains");
fs.mkdirSync(output, {recursive:true});
fs.writeFileSync(path.join(output,"index.html"), html);
console.log("Offline native wallet generated:", Buffer.byteLength(html), "bytes");

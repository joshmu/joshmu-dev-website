// Builds one self-contained page from the drafts: node drafts/innovate/build.mjs <out.html>
import { readFileSync as r, writeFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
const d = dirname(fileURLToPath(import.meta.url));
const mime = { webp: "image/webp", mp4: "video/mp4", woff2: "font/woff2" };
const assets = {};
for (const f of readdirSync(join(d, "assets"))) {
  const ext = f.split(".").pop();
  assets[f] = mime[ext] ? `data:${mime[ext]};base64,${r(join(d, "assets", f), "base64")}` : r(join(d, "assets", f), "utf8").trim();
}
const head = r(join(d, "head.html"), "utf8");
const protos = JSON.parse(r(join(d, "notes.json"), "utf8")).map(({ file, ...p }) => ({ ...p, html: r(join(d, file), "utf8").replace("{{head}}", () => head) }));
const js = (v) => JSON.stringify(v).replace(/</g, "\\u003c");
const out = r(join(d, "shell.html"), "utf8").replace("/*ASSETS*/{}", () => js(assets)).replace("/*PROTOS*/[]", () => js(protos));
writeFileSync(process.argv[2], out);
console.log(process.argv[2], (out.length / 1024).toFixed(0) + " KB");

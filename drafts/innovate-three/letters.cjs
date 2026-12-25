// Inter outlines -> three.js typeface JSON. Usage: node letters-entry.js <opentype.js> <font.ttf>
const opentype = require(process.argv[2]);
const f = opentype.parse(new Uint8Array(require("node:fs").readFileSync(process.argv[3])).buffer);
const k = 1000 / f.unitsPerEm;
const n = (v) => Math.round(v * k);
const glyphs = {};
for (const c of "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz.@ ") {
  const g = f.charToGlyph(c);
  const o = g.path.commands
    .map((p) => (p.type === "Z" ? "" : `${p.type.toLowerCase().replace("c", "b")} ${n(p.x)} ${n(p.y)} ${p.x1 === undefined ? "" : `${n(p.x1)} ${n(p.y1)} `}${p.x2 === undefined ? "" : `${n(p.x2)} ${n(p.y2)} `}`))
    .join("");
  glyphs[c] = { ha: n(g.advanceWidth), o };
}
process.stdout.write(
  JSON.stringify({ glyphs, familyName: "Inter", resolution: 1000, underlineThickness: 50, boundingBox: { yMin: n(f.descender), yMax: n(f.ascender) } }),
);

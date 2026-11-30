// Writes Moneditas' brand art into src/brand (committed; Godot imports it, and tools/art/render_store.gd
// rasterizes the store graphics from it):
//   icon.svg             the app icon (project icon, web favicon, Android launcher, Play icon)
//   icon-foreground.svg  Android adaptive icon: coin → bill, inside the 66 dp safe zone
//   icon-background.svg  Android adaptive icon: paper with faint coin rings
//   icon-monochrome.svg  Android 13 themed icon: the coin's shape in one colour
//   feature.svg          Play feature graphic background, 1024×500 (render_store.gd draws the rest)
//   sound-on.svg, sound-off.svg   the mute button's icons
//   node tools/art/brand.mjs
// Reproducible: the same scripts always write byte-identical files.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { FULL, PAPER, SIMPLE, fmt } from "../../addons/churrinche_kit/art/engraving.mjs";
import { PIECES, pieceParts } from "./pieces.mjs";

// The screen's colours (src/board/board_view.gd, src/screen/game_screen.gd).
const LINE = "#4a3b2e";
const CELL = "#e3d2ba";
const BOARD = "#d1c1ab";

const out = join(dirname(fileURLToPath(import.meta.url)), "../../src/brand");
mkdirSync(out, { recursive: true });

const index = (id) => PIECES.findIndex((p) => p.id === id);

/** A piece w units wide with its top-left at (x, y), turned by deg around its centre. */
function piece(id, level, x, y, w, deg = 0, coinBox = undefined, extra = "") {
  const { w: pw, h: ph, body } = pieceParts(index(id), level, coinBox);
  const k = w / pw;
  // Each placed piece gets its own clip id, so two bills never share one.
  const own = body.replaceAll('id="inside"', `id="inside-${id}"`).replaceAll("url(#inside)", `url(#inside-${id})`);
  const turn = deg ? ` rotate(${deg} ${fmt(pw / 2)} ${fmt(ph / 2)})` : "";
  return `<g transform="translate(${fmt(x)} ${fmt(y)}) scale(${fmt(k)})${turn}">\n${own}${extra}\n</g>`;
}

// Hand-drawn strokes for the few characters the icon needs (an SVG icon can't use the game's font).
// Each glyph sits in a 10 × 16 box; the cent sign is a little smaller, like a lowercase letter.
const GLYPHS = {
  0: "M5,0 C9,0 10,4 10,8 C10,12 9,16 5,16 C1,16 0,12 0,8 C0,4 1,0 5,0 Z",
  1: "M2,3.5 L6,0 L6,16 M2.5,16 L9.5,16",
  5: "M9,0 L2.2,0 L1.2,7 C3,6.2 5,6 7,6.6 C10.2,7.8 10.2,14.6 6.4,15.8 C4,16.5 1.4,16 0,14.2",
  $: "M9,3.2 C7.6,0.6 1.2,0.2 1,4 C0.8,7.8 9.2,7.6 9.2,12 C9.2,16.2 2,16.4 0.4,13 M5,-1.6 L5,17.6",
  "¢": "M8.6,6.6 C7.6,4.6 1.6,4.2 1.6,10 C1.6,15.6 7.4,15.4 8.6,13.2 M5.2,3 L5.2,17.4",
};
/** A value written in strokes, centred on (cx, baseline y), glyphs h units tall. */
function written(text, cx, y, h, ink) {
  const k = h / 16, adv = 12.4;
  const width = (text.length * adv - 2.4) * k;
  let x = cx - width / 2, d = "";
  for (const ch of text) {
    const t = `translate(${fmt(x)} ${fmt(y - h)}) scale(${fmt(k)})`;
    d += `<path d="${GLYPHS[ch]}" transform="${t}" fill="none" stroke="${ink}" stroke-width="${fmt(2.3)}" stroke-linecap="round" stroke-linejoin="round"/>`;
    x += adv * k;
  }
  return "\n" + d;
}
const inkOf = (id) => PIECES[index(id)].ink;

const paper = `<rect x="0" y="0" width="100%" height="100%" fill="${PAPER}"/>`;
const svg = (w, h, body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">\n${body}\n</svg>\n`;

/** The icon's 5¢ coin: its motif a little larger than on the board, the value written under it. */
const ICON_COIN = [36, 10, 128];
/** A thick curved arrow from (x0, y0) to (x1, y1), bending through (cx, cy), with its head. */
function arrow(x0, y0, cx, cy, x1, y1, w) {
  const a = Math.atan2(y1 - cy, x1 - cx), h = w * 2.6;
  const p = (da) => `${fmt(x1 - Math.cos(a + da) * h)},${fmt(y1 - Math.sin(a + da) * h)}`;
  return [
    `<path d="M${fmt(x0)},${fmt(y0)} Q${fmt(cx)},${fmt(cy)} ${fmt(x1 - Math.cos(a) * h * 0.6)},${fmt(y1 - Math.sin(a) * h * 0.6)}" fill="none" stroke="${LINE}" stroke-width="${fmt(w)}" stroke-linecap="round"/>`,
    `<path d="M${fmt(x1)},${fmt(y1)} L${p(0.45)} L${p(-0.45)} Z" fill="${LINE}" stroke="${LINE}" stroke-width="${fmt(w * 0.4)}" stroke-linejoin="round"/>`,
  ].join("\n");
}
/** The icon's subject in a box of side s at (x, y): the 5¢ coin, an arrow, and the $100 bill it becomes. */
const subject = (level, x, y, s) =>
  [
    piece("b100", level, x + s * 0.2, y, s * 0.8, -12, undefined, written("$100", 244, 128, 22, inkOf("b100"))),
    piece("c5", level, x, y + s * 0.34, s * 0.62, 0, ICON_COIN, written("5¢", 100, 178, 30, inkOf("c5"))),
    arrow(x + s * 0.66, y + s * 0.9, x + s * 0.98, y + s * 0.88, x + s * 0.86, y + s * 0.5, s * 0.045),
  ].join("\n");

// The icon: simple detail, since it's mostly seen at 48–96 px.
writeFileSync(join(out, "icon.svg"), svg(512, 512, [paper, subject(SIMPLE, 40, 40, 432)].join("\n")));

// Adaptive icon (432 = 108 dp): the launcher masks to at most the central 66 dp (264 px).
writeFileSync(join(out, "icon-foreground.svg"), svg(432, 432, subject(SIMPLE, 84, 84, 264)));
const rings = [0, 1, 2].map((i) => `<circle cx="216" cy="216" r="${60 + i * 70}" fill="none" stroke="${CELL}" stroke-width="10"/>`);
writeFileSync(join(out, "icon-background.svg"), svg(432, 432, [paper, ...rings].join("\n")));
// Android 13 themed icon: only the shape counts (the launcher tints it): the coin alone, one colour.
const coin = piece("c5", SIMPLE, 84, 84, 264, 0, ICON_COIN, written("5¢", 100, 178, 30, inkOf("c5")));
writeFileSync(join(out, "icon-monochrome.svg"), svg(432, 432, coin.replaceAll(`"${PAPER}"`, '"none"').replaceAll(`"${inkOf("c5")}"`, `"${LINE}"`)));

// Feature graphic: plain paper; tools/art/render_store.gd adds the name, the merge hint and the board
// with the game's own pieces (so they show their values).
writeFileSync(join(out, "feature.svg"), svg(1024, 500, paper));

// The mute button's two states: a speaker with sound waves, and the speaker crossed out.
const speaker = `<path d="M10,25 H21 L34,13 V51 L21,39 H10 Z" fill="${LINE}" stroke="${LINE}" stroke-width="3" stroke-linejoin="round"/>`;
const stroke = (d) => `<path d="${d}" fill="none" stroke="${LINE}" stroke-width="4.5" stroke-linecap="round"/>`;
writeFileSync(join(out, "sound-on.svg"), svg(64, 64, [speaker, stroke("M41,24 Q46,32 41,40"), stroke("M47,17 Q57,32 47,47")].join("\n")));
writeFileSync(join(out, "sound-off.svg"), svg(64, 64, [speaker, stroke("M42,24 L56,40 M56,24 L42,40")].join("\n")));

console.log("wrote 7 SVGs to src/brand");

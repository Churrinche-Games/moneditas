// Writes Moneditas' brand art into src/brand (committed; Godot imports it, and tools/art/render_store.gd
// rasterizes the store graphics from it):
//   icon.svg             the app icon (project icon, web favicon, Android launcher, Play icon)
//   icon-foreground.svg  Android adaptive icon: the coin and the bill inside the 66 dp safe zone
//   icon-background.svg  Android adaptive icon: paper with faint coin rings
//   icon-monochrome.svg  Android 13 themed icon: the coin's shape in one colour
//   feature.svg          Play feature graphic, 1024×500: a game on the board (the name is added later)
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
function piece(id, level, x, y, w, deg = 0, coinBox = undefined) {
  const { w: pw, h: ph, body } = pieceParts(index(id), level, coinBox);
  const k = w / pw;
  // Each placed piece gets its own clip id, so two bills never share one.
  const own = body.replaceAll('id="inside"', `id="inside-${id}"`).replaceAll("url(#inside)", `url(#inside-${id})`);
  const turn = deg ? ` rotate(${deg} ${fmt(pw / 2)} ${fmt(ph / 2)})` : "";
  return `<g transform="translate(${fmt(x)} ${fmt(y)}) scale(${fmt(k)})${turn}">\n${own}\n</g>`;
}

const paper = `<rect x="0" y="0" width="100%" height="100%" fill="${PAPER}"/>`;
const svg = (w, h, body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">\n${body}\n</svg>\n`;

/** On the icon the coin carries no value, so its motif is centred and larger. */
const ICON_COIN = [24, 24, 152];
/** The icon's subject in a box of side s at (x, y): a $100 bill tilted behind the 5¢ coin. */
const subject = (level, x, y, s) =>
  [piece("b100", level, x + s * 0.18, y + s * 0.02, s * 0.82, -14), piece("c5", level, x, y + s * 0.3, s * 0.68, 0, ICON_COIN)].join("\n");

// The icon: simple detail, since it's mostly seen at 48–96 px.
writeFileSync(join(out, "icon.svg"), svg(512, 512, [paper, subject(SIMPLE, 40, 40, 432)].join("\n")));

// Adaptive icon (432 = 108 dp): the launcher masks to at most the central 66 dp (264 px).
writeFileSync(join(out, "icon-foreground.svg"), svg(432, 432, subject(SIMPLE, 84, 84, 264)));
const rings = [0, 1, 2].map((i) => `<circle cx="216" cy="216" r="${60 + i * 70}" fill="none" stroke="${CELL}" stroke-width="10"/>`);
writeFileSync(join(out, "icon-background.svg"), svg(432, 432, [paper, ...rings].join("\n")));
// Android 13 themed icon: only the shape counts (the launcher tints it): the coin alone, one colour.
const coin = piece("c5", SIMPLE, 84, 84, 264, 0, ICON_COIN);
const inkOf = PIECES[index("c5")].ink;
writeFileSync(join(out, "icon-monochrome.svg"), svg(432, 432, coin.replaceAll(`"${PAPER}"`, '"none"').replaceAll(`"${inkOf}"`, `"${LINE}"`)));

// Feature graphic: a game in progress on the 4×4 board at the right; the left is left for the name.
const BX = 572, BY = 34, SIDE = 432, GAP = 10;
const cell = (SIDE - GAP * 5) / 4;
const layout = ["c5", "", "c25", "p1", "", "c10", "p5", "b20", "c5", "c50", "b100", "b500", "", "c10", "p2", "b1000"];
const feature = [paper, `<rect x="${BX}" y="${BY}" width="${SIDE}" height="${SIDE}" rx="6" fill="${BOARD}"/>`];
layout.forEach((id, i) => {
  const cx = BX + GAP + (i % 4) * (cell + GAP), cy = BY + GAP + Math.floor(i / 4) * (cell + GAP);
  feature.push(`<rect x="${fmt(cx)}" y="${fmt(cy)}" width="${fmt(cell)}" height="${fmt(cell)}" fill="${CELL}"/>`);
  if (!id) return;
  const m = cell * 0.06, w = cell - m * 2;
  const bill = id.startsWith("b");
  feature.push(piece(id, FULL, cx + m, cy + (bill ? (cell - w / 2) / 2 : m), w));
});
writeFileSync(join(out, "feature.svg"), svg(1024, 500, feature.join("\n")));

// The mute button's two states: a speaker with sound waves, and the speaker crossed out.
const speaker = `<path d="M10,25 H21 L34,13 V51 L21,39 H10 Z" fill="${LINE}" stroke="${LINE}" stroke-width="3" stroke-linejoin="round"/>`;
const stroke = (d) => `<path d="${d}" fill="none" stroke="${LINE}" stroke-width="4.5" stroke-linecap="round"/>`;
writeFileSync(join(out, "sound-on.svg"), svg(64, 64, [speaker, stroke("M41,24 Q46,32 41,40"), stroke("M47,17 Q57,32 47,47")].join("\n")));
writeFileSync(join(out, "sound-off.svg"), svg(64, 64, [speaker, stroke("M42,24 L56,40 M56,24 L42,40")].join("\n")));

console.log("wrote 7 SVGs to src/brand");

// Moneditas' 17 pieces: coins and bills in the Churrinche engraving style. One ink each, on paper.
// A coin is a disc with a double rim; a bill is a 2:1 note with a plain frame. The motif sits in the
// upper part of a coin and the left of a bill, leaving room for the value, which the game sets as
// text (never part of the drawing). Order and inks match src/pieces/pieces.gd.
import { Drawing, PAPER } from "../../addons/churrinche_kit/art/engraving.mjs";
import * as M from "./motifs.mjs";
import * as A from "./animals.mjs";

/** frame: the motif's own [x, y, size] square (Bichoku's animals use 10..210 × 20..216). */
const NEW = [0, 0, 200];
const ANIMAL = [10, 18, 200];
/** Headshots are zoomed in like the bills' portraits: the neck runs off the bottom of the frame. */
const HEADSHOT = [10, 8, 170];
/** Bichoku's full-body animals, zoomed in on the head the same way: [x, y, size] of their frame. */
const CONDOR_HEAD = [-22, 0, 218];
const BALLENA_HEAD = [-10, -12, 220];
const YAGUARETE_HEAD = [-76, -6, 260];
const HORNERO_HEAD = [-26, -10, 214];

export const PIECES = [
  { id: "c5", ink: "#a35f2c", draw: M.sol, frame: NEW },
  { id: "c10", ink: "#8a7424", draw: M.escudo, frame: NEW },
  { id: "c25", ink: "#5f6a70", draw: M.cabildo, frame: NEW },
  { id: "c50", ink: "#7a5a1e", draw: M.casaTucuman, frame: NEW },
  { id: "p1", ink: "#4a5aa0", draw: M.jacaranda, frame: NEW },
  { id: "p2", ink: "#a8477a", draw: M.paloBorracho, frame: NEW },
  { id: "p5", ink: "#a0522d", draw: M.arrayan, frame: NEW },
  { id: "p10", ink: "#5a6b2e", draw: M.calden, frame: NEW },
  { id: "b20", ink: "#9c3b2e", draw: M.guanacoHead, frame: NEW, box: HEADSHOT },
  { id: "b50", ink: "#4f5a66", draw: A.condor, frame: ANIMAL, box: CONDOR_HEAD },
  { id: "b100", ink: "#6a3f86", draw: M.tarucaHead, frame: NEW, box: HEADSHOT },
  { id: "b200", ink: "#2a6a6e", draw: A.ballena, frame: ANIMAL, box: BALLENA_HEAD },
  { id: "b500", ink: "#3d7a45", draw: A.yaguarete, frame: ANIMAL, box: YAGUARETE_HEAD },
  { id: "b1000", ink: "#b5532a", draw: A.hornero, frame: ANIMAL, box: HORNERO_HEAD },
  { id: "b2000", ink: "#8a4a62", draw: M.malbran, frame: NEW },
  { id: "b10000", ink: "#2f5f8f", draw: M.bandera, frame: NEW },
  { id: "b20000", ink: "#6b4a2a", draw: M.casaAlberdi, frame: NEW },
];

const FIRST_BILL = 8; // index of b20
/** The SVGs are drawn at twice their viewBox so Godot imports them crisp. */
const PIXELS = 2;

function svg(w, h, body) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w * PIXELS}" height="${h * PIXELS}">\n${body}\n</svg>\n`;
}

/** The motif's drawing placed in the box [x, y, size]. */
function placed(piece, level, box) {
  const m = new Drawing(level);
  piece.draw(m, piece.ink);
  const [fx, fy, fs] = piece.frame;
  const [x, y, size] = box;
  const s = size / fs;
  return `<g transform="translate(${x} ${y}) scale(${+s.toFixed(4)}) translate(${-fx} ${-fy})">\n${m.items.join("\n")}\n</g>`;
}

/** A piece's drawing as {w, h, body}: the SVG's size in units and its contents, for placing elsewhere. */
export function pieceParts(index, level, coinBox) {
  const svgText = pieceSvg(index, level, coinBox);
  const [, w, h] = svgText.match(/viewBox="0 0 (\d+) (\d+)"/);
  const body = svgText.slice(svgText.indexOf(">") + 2, svgText.lastIndexOf("</svg>") - 1);
  return { w: +w, h: +h, body };
}

/** coinBox: where a coin's motif goes; the default leaves room below it for the value. */
export function pieceSvg(index, level, coinBox = [44, 14, 112]) {
  const p = PIECES[index];
  const d = new Drawing(level);
  if (index < FIRST_BILL) {
    d.circle(100, 100, 96, { fill: PAPER, stroke: p.ink, "stroke-width": 3 * level.ow });
    d.circle(100, 100, 87, { fill: "none", stroke: p.ink, "stroke-width": 1.2 * level.ln });
    return svg(200, 200, d.items.join("\n") + "\n" + placed(p, level, coinBox));
  }
  d.add("rect", { x: 2, y: 2, width: 296, height: 146, rx: 8, fill: PAPER, stroke: p.ink, "stroke-width": 3 * level.ow });
  const frame = `<rect x="10" y="10" width="280" height="130" rx="4" fill="none" stroke="${p.ink}" stroke-width="${+(1.2 * level.ln).toFixed(2)}"/>`;
  const clip = `<clipPath id="inside"><rect x="10" y="10" width="186" height="130" rx="4"/></clipPath>`;
  const motif = `<g clip-path="url(#inside)">\n${placed(p, level, p.box ?? [16, 12, 126])}\n</g>`;
  return svg(300, 150, `${clip}\n${d.items.join("\n")}\n${motif}\n${frame}`);
}

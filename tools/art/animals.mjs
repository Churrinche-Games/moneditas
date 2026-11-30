// Bichoku's animals reused on Moneditas' bills: guanaco ($20), cóndor ($50), ballena ($200),
// yaguareté ($500), hornero ($1000). Copied from ~/src/bichoku/tools/art/animals.mjs (same studio,
// same style). Frame: x 10..210, y 20..216; subjects face right, three-quarter view.
import { PAPER, band, clamp, ell } from "../../addons/churrinche_kit/art/engraving.mjs";

const PI = Math.PI;
/** Nearly horizontal, gently curved lines: the default family for bodies. */
const BODY = (cx, a = 0.7) => ({ circles: [cx, -160], r0: 190, r1: 360, a0: PI / 2 - a, a1: PI / 2 + a, sp: 2.6 });

/** A closed path through points from f(t), t in 0..1 (for fluffy, bumpy outlines). */
function loop(n, f) {
  const pts = [];
  for (let i = 0; i < n; i++) {
    const [x, y] = f(i / n);
    pts.push(`${x.toFixed(1)},${y.toFixed(1)}`);
  }
  return `M${pts.join("L")}Z`;
}

export function hornero(dr, ink) {
  const L = dr.L;
  const BROW = band(128, 118, 36, 44, -PI * 0.86, -PI * 0.28, 5 * L.st);
  const sil = "M100,40 C136,40 158,64 160,96 L184,103 L160,112 C158,152 136,192 100,192 C72,192 54,178 46,158 L22,168 L38,146 C36,138 36,130 38,122 C44,72 66,40 100,40 Z";
  dr.path(sil, { fill: PAPER });
  dr.engrave(sil, ink, (x, y) => {
    if (Math.hypot(x - 130, y - 86) < 8) return 0;
    if (dr.inside(BROW, x, y)) return 0; // pale eyebrow
    if (ell(x, y, 142, 124, 17, 24) < 1) return 0.05; // pale throat
    if (x < 48) return 0.75; // tail
    const f = clamp(ell(x, y, 100, 116, 62, 78));
    let t = 0.2 + 0.55 * f ** 3 + (x < 100 ? 0.15 * f * f : 0);
    if (ell(x, y, 84, 140, 36, 30) < 1) t += 0.25; // wing a shade darker
    return t;
  }, BODY(100));
  dr.outline(sil, ink);
  dr.path(BROW, { fill: PAPER, stroke: ink, "stroke-width": 1 * L.ln, "stroke-linejoin": "round" });
  dr.circle(130, 86, 7.6 * L.ey, { fill: PAPER });
  dr.line("M54,114 C62,150 92,172 124,164", ink, 1.4);
  dr.line("M160,104 L176,104", ink, 1.3);
  dr.ellipse(130, 86, 5 * L.ey, 5.6 * L.ey, { fill: ink });
  dr.circle(130 + 1.6 * L.ey, 86 - 2 * L.ey, 1.5 * L.ey, { fill: PAPER });
  dr.line("M94,190 L92,204 M86,206 L98,204 M114,188 L116,204 M110,206 L122,204", ink, 1.8);
}

// --- the seven new animals (checkpoint 1: shapes) ---------------------------------------------

export function yaguarete(dr, ink) {
  const sil =
    "M100,60 C92,50 94,36 106,35 C113,35 118,40 120,43 C128,39 138,38 145,41 C149,32 162,31 165,42 " +
    "C167,50 163,56 161,60 C169,65 173,71 175,77 C183,78 189,85 188,93 C187,101 180,106 171,107 C165,109 160,113 156,118 " +
    "C154,120 152,122 151,122 C157,140 159,170 157,195 " +
    "C157,202 150,204 140,204 L78,204 C66,204 58,200 55,193 C38,197 22,187 22,169 C22,154 31,145 41,147 " +
    "C47,149 47,157 41,161 C35,166 38,178 55,178 C57,150 67,120 88,104 C90,90 94,72 100,60 Z";
  const MUZZLE = "M160,92 C164,84 182,82 186,90 C189,98 182,104 172,104 C164,104 158,99 160,92 Z";
  const CHEST = "M136,124 C146,118 156,128 156,150 C156,176 152,196 144,200 C134,196 130,170 130,150 C130,136 132,128 136,124 Z";
  const spots = [[88, 128], [112, 132], [104, 160], [80, 160], [124, 182], [92, 188], [116, 64], [134, 58]];
  dr.path(sil, { fill: PAPER });
  dr.engrave(sil, ink, (x, y) => {
    if (Math.hypot(x - 146, y - 74) < 9) return 0;
    if (dr.inside(MUZZLE, x, y) || dr.inside(CHEST, x, y)) return 0;
    const f = clamp(ell(x, y, 104, 130, 64, 80));
    return 0.38 + 0.5 * f ** 3;
  }, BODY(104));
  for (const [sx, sy] of dr.L.simple ? spots.slice(0, 6) : spots) {
    // rosette: a broken dark ring around a paler centre
    const r = dr.L.simple ? 8 : 6.5;
    dr.circle(sx, sy, r, {
      fill: PAPER, stroke: ink, "stroke-width": 2.6 * dr.L.ln,
      "stroke-dasharray": dr.L.simple ? "9 4" : "7 3", "stroke-linecap": "round",
    });
  }
  dr.outline(sil, ink);
  dr.path(MUZZLE, { fill: "none", stroke: ink, "stroke-width": 1.1 * dr.L.ln });
  dr.path(CHEST, { fill: "none", stroke: ink, "stroke-width": 1.1 * dr.L.ln });
  dr.path("M172,85 C173,79 189,79 190,85 C190,91 184,95 181,95 C177,95 171,91 172,85 Z", { fill: ink }); // a cat's rounded nose
  for (const [wx, wy] of [[168, 92], [172, 98], [166, 98], [176, 101]]) dr.circle(wx, wy, 0.9 * dr.L.ln, { fill: ink }); // whisker spots
  dr.line("M181,95 L181,99 M176,102 C179,104 181,101 181,99 C181,101 184,104 187,102", ink, 1.2); // mouth
  dr.line("M104,44 C108,46 110,50 110,54 M152,44 C155,46 156,50 155,54", ink, 1.2);
  dr.line("M138,200 L138,192 M146,200 L146,192", ink, 1.2);
  dr.eye(146, 74, 4.6, ink);
}


export function condor(dr, ink) {
  // Four long primaries, spread like fingers.
  const LEFT = [[94, 100], [66, 84], [38, 84], [14, 96], [6, 110], [24, 112], [10, 126], [28, 126],
    [18, 142], [36, 138], [34, 154], [50, 146], [62, 152], [80, 148], [92, 140]];
  const wing = (pts) => "M" + pts.map(([x, y]) => `${x},${y}`).join(" L") + " Z";
  const SPREAD = LEFT.map(([x, y]) => [Math.round(94 + (x - 94) * 0.9), Math.round(100 + (y - 100) * 0.9)]);
  const WING_L = wing(SPREAD);
  const WING_R = wing(SPREAD.map(([x, y]) => [220 - x, y]).reverse());
  const BODY_SIL = "M112,92 C132,92 142,116 142,142 C142,170 130,190 112,190 C94,190 82,170 82,142 C82,116 92,92 112,92 Z";
  const HEAD = "M106,92 C104,78 110,64 122,61 C132,58 140,62 142,68 C149,68 155,73 155,81 C155,87 151,89 148,86 C148,83 146,81 143,81 C139,87 132,91 124,94 Z";
  const RUFF = loop(60, (t) => {
    const a = t * PI * 2;
    const r = 1 + 0.12 * Math.abs(Math.sin(a * 7));
    return [114 + Math.cos(a) * 22 * r, 94 + Math.sin(a) * 8 * r];
  });
  const patch = (x, y, sx) => {
    const d = Math.hypot(x - sx, y - 100);
    return d > 26 && d < 44 && y < 132;
  };
  for (const [w, sx] of [[WING_R, 126], [WING_L, 94]]) {
    dr.path(w, { fill: PAPER });
    dr.engrave(w, ink, (x, y) => (patch(x, y, sx) ? 0.05 : 0.88), BODY(112));
    dr.outline(w, ink);
  }
  dr.line("M104,186 L102,204 M95,206 L110,206 M120,186 L122,204 M116,206 L131,206", ink, 2.2);
  dr.path(BODY_SIL, { fill: PAPER });
  dr.engrave(BODY_SIL, ink, (x, y) => 0.75 + 0.2 * clamp(ell(x, y, 112, 142, 30, 48)) ** 3, BODY(112));
  dr.outline(BODY_SIL, ink);
  dr.path(HEAD, { fill: PAPER });
  dr.engrave(HEAD, ink, (x, y) => (Math.hypot(x - 127, y - 72) < 7 || x > 144 ? 0 : 0.55), BODY(120, 0.5));
  dr.outline(HEAD, ink);
  dr.path(RUFF, { fill: PAPER, stroke: ink, "stroke-width": 1.3 * dr.L.ow, "stroke-linejoin": "round" });
  dr.line("M144,73 C148,75 152,79 153,84", ink, 1.1); // beak edge
  dr.eye(127, 72, 3.8, ink);
}

export function guanaco(dr, ink) {
  const sil =
    "M38,108 C38,94 54,88 76,88 C98,88 112,90 122,94 C126,78 132,62 138,52 C138,42 140,32 144,28 " +
    "C147,25 151,28 150,34 C152,38 154,40 157,41 C162,44 168,50 174,57 C178,63 176,69 168,69 " +
    "C160,69 154,67 150,71 C146,83 144,100 140,116 C138,132 128,140 112,142 C90,144 66,144 50,138 " +
    "C42,132 38,122 38,108 Z";
  const legs = ["M54,136 L50,170 L54,204", "M68,140 L68,172 L72,204", "M120,138 L124,170 L122,204", "M132,132 L138,168 L136,202"];
  for (const leg of legs) dr.line(leg, ink, 3.4);
  dr.line("M48,204 L58,204 M66,205 L76,205 M116,205 L126,205 M130,203 L140,203", ink, 2.4); // hooves
  dr.path(sil, { fill: PAPER });
  dr.engrave(sil, ink, (x, y) => {
    if (Math.hypot(x - 154, y - 50) < 8) return 0;
    if (y > 118 && x < 132) return 0.08; // pale belly
    if (x > 156 && y > 52) return 0.55; // grey muzzle
    const f = clamp(ell(x, y, 92, 104, 60, 44));
    return 0.68 + 0.3 * f ** 3;
  }, BODY(92));
  dr.outline(sil, ink);
  dr.line("M38,100 C32,104 30,112 34,118", ink, 2.4); // tail
  dr.line("M143,32 C144,38 146,42 150,44", ink, 1); // inner ear
  dr.circle(172, 62, 1.6, { fill: ink });
  dr.eye(154, 50, 4.2, ink);
}

export function ballena(dr, ink) {
  const sil =
    "M98,186 C102,160 104,132 104,110 C90,104 62,96 42,80 C34,74 28,66 26,58 C46,58 76,66 96,76 " +
    "C102,79 106,82 110,86 C114,82 118,79 124,76 C144,66 174,56 194,56 C192,64 186,70 180,76 " +
    "C162,94 136,104 118,110 C118,132 122,160 126,186 Z";
  dr.path(sil, { fill: PAPER });
  dr.engrave(sil, ink, (x, y) => {
    const f = clamp(ell(x, y, 110, 110, 90, 80));
    let t = 0.55 + 0.35 * f;
    if (y < 82 && Math.abs(x - 110) > 40) t -= 0.25; // light catching the upper edge of the flukes
    return t;
  }, { rays: [110, 300], n: 360, r0: 90, r1: 260, sp: 2.6 });
  dr.outline(sil, ink);
  dr.line("M40,192 C56,186 70,186 84,190 C96,194 110,194 124,190 C140,186 156,186 176,192", ink, 1.6);
  dr.line("M58,202 C74,198 88,198 104,202 M120,202 C134,198 148,198 162,202", ink, 1.3);
  dr.line("M30,66 C28,74 26,80 28,86 M194,62 C196,70 198,76 196,82", ink, 1.2); // water falling
  dr.circle(28, 94, 1.8, { fill: ink });
  dr.circle(196, 90, 1.8, { fill: ink });
}

// The new motifs for Moneditas' pieces, in the Churrinche engraving style (one ink, on paper).
// Frame: x 0..200, y 0..200, subject centred. Deliberately simplified: one subject each, no
// portraits, nothing copied from a real coin's or bill's layout.
import { PAPER, clamp, ell } from "../../addons/churrinche_kit/art/engraving.mjs";

const PI = Math.PI;
/** Nearly straight horizontal lines over the whole frame. */
const HLINES = { circles: [100, -500], r0: 500, r1: 720, a0: PI / 2 - 0.26, a1: PI / 2 + 0.26, sp: 2.6 };
/** Concentric rings around a point. */
const RINGS = (cx, cy, r1) => ({ circles: [cx, cy], r0: 2, r1, a0: 0, a1: PI * 2, sp: 2.6 });

/** A closed path through points from f(t), t in 0..1. */
function loop(n, f) {
  const pts = [];
  for (let i = 0; i < n; i++) {
    const [x, y] = f(i / n);
    pts.push(`${x.toFixed(1)},${y.toFixed(1)}`);
  }
  return `M${pts.join("L")}Z`;
}

const rect = (x, y, w, h) => `M${x},${y} L${x + w},${y} L${x + w},${y + h} L${x},${y + h} Z`;
/** A doorway or arch: a rectangle with a round top. */
const arch = (x, y, w, h) => {
  const r = w / 2;
  return `M${x},${y + h} L${x},${y + r} C${x},${y + r * 0.45} ${x + r * 0.45},${y} ${x + r},${y} C${x + r * 1.55},${y} ${x + w},${y + r * 0.45} ${x + w},${y + r} L${x + w},${y + h} Z`;
};
/** A pointed leaf from (x, y) towards angle a. */
function leaf(x, y, a, len, w) {
  const c = Math.cos(a), s = Math.sin(a), nx = -s, ny = c;
  const tx = x + c * len, ty = y + s * len;
  const m1x = x + c * len * 0.5 + nx * w, m1y = y + s * len * 0.5 + ny * w;
  const m2x = x + c * len * 0.5 - nx * w, m2y = y + s * len * 0.5 - ny * w;
  return `M${x.toFixed(1)},${y.toFixed(1)} Q${m1x.toFixed(1)},${m1y.toFixed(1)} ${tx.toFixed(1)},${ty.toFixed(1)} Q${m2x.toFixed(1)},${m2y.toFixed(1)} ${x.toFixed(1)},${y.toFixed(1)} Z`;
}
/** A bumpy, cloud-like crown. */
const crown = (cx, cy, rx, ry, bumps, depth = 0.08) =>
  loop(160, (t) => {
    const a = t * PI * 2;
    const r = 1 + depth * Math.abs(Math.sin(a * bumps));
    return [cx + Math.cos(a) * rx * r, cy + Math.sin(a) * ry * r];
  });

// --- coins ----------------------------------------------------------------------------------------

/** 5¢: the Sol de Mayo, a sun with a face and alternating straight and wavy rays. */
export function sol(dr, ink) {
  const cx = 100, cy = 100, R = 36;
  for (let k = 0; k < 16; k++) {
    const a = (k / 16) * PI * 2 - PI / 2;
    const c = Math.cos(a), s = Math.sin(a), nx = -s, ny = c;
    if (k % 2 === 0) {
      const b = 5.5, r0 = R + 4, r1 = 86;
      dr.path(`M${(cx + c * r0 + nx * b).toFixed(1)},${(cy + s * r0 + ny * b).toFixed(1)} L${(cx + c * r1).toFixed(1)},${(cy + s * r1).toFixed(1)} L${(cx + c * r0 - nx * b).toFixed(1)},${(cy + s * r0 - ny * b).toFixed(1)} Z`, { fill: ink });
    } else {
      const pts = [];
      for (let i = 0; i <= 12; i++) {
        const r = R + 6 + (i / 12) * 36, w = Math.sin((i / 12) * PI * 3) * 4;
        pts.push(`${(cx + c * r + nx * w).toFixed(1)},${(cy + s * r + ny * w).toFixed(1)}`);
      }
      dr.line(`M${pts.join(" L")}`, ink, 2.4);
    }
  }
  const face = loop(120, (t) => [cx + Math.cos(t * PI * 2) * R, cy + Math.sin(t * PI * 2) * R]);
  dr.path(face, { fill: PAPER });
  dr.engrave(face, ink, (x, y) => {
    const d = Math.hypot(x - cx, y - cy) / R;
    return 0.1 + 0.55 * d ** 4;
  }, RINGS(cx, cy, R));
  dr.outline(face, ink);
  dr.ellipse(cx - 12, cy - 6, 3.4 * dr.L.ey, 4 * dr.L.ey, { fill: ink });
  dr.ellipse(cx + 12, cy - 6, 3.4 * dr.L.ey, 4 * dr.L.ey, { fill: ink });
  dr.line(`M${cx - 18},${cy - 15} C${cx - 14},${cy - 18} ${cx - 9},${cy - 18} ${cx - 6},${cy - 15} M${cx + 6},${cy - 15} C${cx + 9},${cy - 18} ${cx + 14},${cy - 18} ${cx + 18},${cy - 15}`, ink, 1.4);
  dr.line(`M${cx},${cy - 4} L${cx - 3},${cy + 6} L${cx + 2},${cy + 7}`, ink, 1.4);
  dr.line(`M${cx - 11},${cy + 14} C${cx - 5},${cy + 20} ${cx + 5},${cy + 20} ${cx + 11},${cy + 14}`, ink, 1.8);
}

/** 10¢: the coat of arms, simplified: an oval, the pike and cap, clasped hands, a rising sun, laurels. */
export function escudo(dr, ink) {
  const cx = 100, cy = 106, rx = 40, ry = 52;
  // Laurels.
  for (const side of [-1, 1]) {
    for (let i = 0; i < 9; i++) {
      const t = i / 8;
      const a = PI / 2 + side * (0.25 + t * 2.1);
      const x = cx + Math.cos(a) * (rx + 14), y = cy + 6 + Math.sin(a) * (ry + 12);
      const tang = a + side * PI / 2;
      dr.path(leaf(x, y, tang - side * 0.5, 15, 4.2), { fill: PAPER, stroke: ink, "stroke-width": 1.3 * dr.L.ln });
    }
  }
  // Rising sun on top.
  for (let k = 0; k < 9; k++) {
    const a = PI + (k / 8) * PI;
    dr.line(`M${(cx + Math.cos(a) * 16).toFixed(1)},${(cy - ry - 2 + Math.sin(a) * 16).toFixed(1)} L${(cx + Math.cos(a) * 26).toFixed(1)},${(cy - ry - 2 + Math.sin(a) * 26).toFixed(1)}`, ink, 1.8);
  }
  dr.path(`M${cx - 12},${cy - ry - 2} A12,12 0 0 1 ${cx + 12},${cy - ry - 2} Z`, { fill: PAPER, stroke: ink, "stroke-width": 1.6 * dr.L.ln });
  const oval = loop(120, (t) => [cx + Math.cos(t * PI * 2) * rx, cy + Math.sin(t * PI * 2) * ry]);
  dr.path(oval, { fill: PAPER });
  // The upper half is the blue field: engraved; the lower half stays paper.
  dr.engrave(oval, ink, (x, y) => (y < cy ? 0.6 : 0), HLINES);
  dr.outline(oval, ink);
  dr.line(`M${cx - rx},${cy} L${cx + rx},${cy}`, ink, 1.4);
  // The pike with the cap.
  dr.line(`M${cx},${cy + ry - 8} L${cx},${cy - 30}`, ink, 2.4);
  const cap = `M${cx - 9},${cy - 28} C${cx - 10},${cy - 40} ${cx - 2},${cy - 46} ${cx + 8},${cy - 42} C${cx + 4},${cy - 40} ${cx + 8},${cy - 34} ${cx + 9},${cy - 28} Z`;
  dr.path(cap, { fill: ink });
  // Two clasped hands across the middle.
  const hands = `M${cx - 32},${cy + 8} C${cx - 18},${cy + 2} ${cx - 8},${cy + 2} ${cx},${cy + 6} C${cx + 8},${cy + 2} ${cx + 18},${cy + 2} ${cx + 32},${cy + 8} L${cx + 32},${cy + 20} C${cx + 18},${cy + 22} ${cx + 8},${cy + 22} ${cx},${cy + 18} C${cx - 8},${cy + 22} ${cx - 18},${cy + 22} ${cx - 32},${cy + 20} Z`;
  dr.path(hands, { fill: PAPER, stroke: ink, "stroke-width": 1.6 * dr.L.ln, "stroke-linejoin": "round" });
  dr.line(`M${cx - 6},${cy + 8} L${cx - 6},${cy + 16} M${cx - 1},${cy + 8} L${cx - 1},${cy + 17} M${cx + 4},${cy + 8} L${cx + 4},${cy + 16}`, ink, 1.1);
}

/** 25¢: the Cabildo: two floors of arches and the central tower. */
export function cabildo(dr, ink) {
  const body = rect(18, 104, 164, 60);
  const tower = `M86,104 L86,62 L114,62 L114,104 Z`;
  const dome = `M84,62 C84,46 116,46 116,62 Z`;
  const arches = [];
  for (let i = 0; i < 5; i++) {
    const x = 26 + i * 32;
    if (i !== 2) arches.push(arch(x, 140, 20, 24), arch(x, 112, 20, 20));
  }
  arches.push(arch(92, 136, 16, 28), arch(93, 72, 14, 22));
  const isArch = (x, y) => arches.some((a) => dr.inside(a, x, y));
  for (const part of [body, tower]) {
    dr.path(part, { fill: PAPER });
    dr.engrave(part, ink, (x, y) => (isArch(x, y) ? 0.88 : y < 110 && part === body ? 0.35 : 0.08), HLINES);
  }
  dr.path(dome, { fill: PAPER });
  dr.engrave(dome, ink, (x) => 0.2 + 0.5 * clamp((x - 84) / 32) ** 2, HLINES);
  for (const a of arches) dr.outline(a, ink, 1.3);
  dr.outline(body, ink);
  dr.outline(tower, ink);
  dr.outline(dome, ink);
  dr.line("M14,104 L186,104 M14,136 L186,136 M82,62 L118,62", ink, 2.2);
  dr.line("M100,46 L100,34 M95,39 L105,39", ink, 1.6);
  dr.line("M6,166 L194,166", ink, 1.8);
}

/** 50¢: the Casa de Tucumán: a white wall, the baroque portal with twisted columns, barred windows. */
export function casaTucuman(dr, ink) {
  const wall = rect(14, 96, 172, 70);
  const door = arch(86, 116, 28, 50);
  const windows = [rect(32, 112, 26, 34), rect(142, 112, 26, 34)];
  dr.path(wall, { fill: PAPER });
  dr.engrave(wall, ink, (x, y) => {
    if (dr.inside(door, x, y)) return 0.9;
    if (windows.some((w) => dr.inside(w, x, y))) return 0.75;
    return y > 156 ? 0.3 : 0.05;
  }, HLINES);
  dr.outline(wall, ink);
  // The portal: two twisted columns and a curling pediment.
  for (const x of [76, 124]) {
    const zig = [];
    for (let y = 166; y >= 108; y -= 4) zig.push(`${x + ((y / 4) % 2 ? -3 : 3)},${y}`);
    dr.line(`M${zig.join(" L")}`, ink, 1.6);
    dr.line(`M${x - 5},166 L${x + 5},166 M${x - 5},108 L${x + 5},108`, ink, 1.8);
  }
  const ped = "M70,106 C70,92 82,84 92,86 C88,74 112,74 108,86 C118,84 130,92 130,106 Z";
  dr.path(ped, { fill: PAPER });
  dr.engrave(ped, ink, () => 0.3, HLINES);
  dr.outline(ped, ink, 1.6);
  dr.outline(door, ink, 1.6);
  for (const w of windows) dr.outline(w, ink, 1.6);
  dr.line("M37,112 L37,146 M42,112 L42,146 M47,112 L47,146 M52,112 L52,146 M147,112 L147,146 M152,112 L152,146 M157,112 L157,146 M162,112 L162,146", ink, 1.2);
  dr.line("M10,96 L190,96", ink, 2.4);
  dr.line("M6,168 L194,168", ink, 1.8);
}

/** Lines that run along a trunk (nearly vertical). */
const VLINES = { circles: [-400, 100], r0: 420, r1: 660, a0: -0.3, a1: 0.3, sp: 2.6 };

/** A leafy clump: a bumpy disc, shaded towards its lower right like a rounded mass of leaves. */
function clump(dr, ink, cx, cy, r, { pale = () => false, shade = 0 } = {}) {
  const c = crown(cx, cy, r, r * 0.86, 7, 0.09);
  dr.path(c, { fill: PAPER });
  dr.engrave(c, ink, (x, y) => {
    if (pale(x, y)) return 0.06;
    const d = clamp(ell(x, y, cx - r * 0.25, cy - r * 0.3, r * 1.3, r * 1.2));
    return 0.18 + shade + 0.6 * d ** 2;
  }, HLINES);
  dr.outline(c, ink, 1.6);
}

/** A tree: the trunk and branches, then the clumps from back to front, then the ground. */
function tree(dr, ink, { trunk, trunkTone = () => 0.5, branches = [], clumps, pale, ground }) {
  for (const t of [].concat(trunk)) {
    dr.path(t, { fill: PAPER });
    dr.engrave(t, ink, trunkTone, VLINES);
    dr.outline(t, ink);
  }
  for (const b of branches) dr.line(b, ink, 3);
  for (const [cx, cy, r, shade = 0] of clumps) clump(dr, ink, cx, cy, r, { pale, shade });
  dr.line(ground, ink, 1.8);
}

/** $1: the jacarandá: a wide, airy crown of blossom on a forked trunk. */
export function jacaranda(dr, ink) {
  tree(dr, ink, {
    trunk: "M92,186 C94,166 96,148 92,128 L98,126 C102,144 104,166 108,186 Z",
    branches: ["M94,130 C84,112 70,100 52,92", "M96,128 C98,108 96,90 92,72", "M100,130 C112,112 128,100 148,92", "M98,118 C110,100 120,84 126,70"],
    clumps: [[60, 82, 24], [100, 56, 28], [140, 80, 24], [78, 104, 20, 0.1], [122, 104, 20, 0.1], [100, 92, 22, 0.05]],
    // Blossom: pale speckles over the crown.
    pale: (x, y) => Math.sin(x * 0.33) * Math.sin(y * 0.41) > 0.55,
    ground: "M62,188 L138,188",
  });
}

/** $2: the palo borracho: a swollen, thorny, bottle-shaped trunk and a crown held up on branches. */
export function paloBorracho(dr, ink) {
  tree(dr, ink, {
    trunk: "M80,186 C64,164 64,136 80,114 C86,104 90,92 92,82 L108,82 C110,92 114,104 120,114 C136,136 136,164 120,186 Z",
    trunkTone: (x) => 0.15 + 0.5 * clamp((x - 70) / 64) ** 2,
    branches: ["M94,86 C86,72 74,62 60,56", "M100,84 C100,68 100,56 100,44", "M106,86 C114,72 126,62 140,56"],
    clumps: [[58, 50, 20], [100, 36, 22], [142, 50, 20], [80, 62, 16, 0.1], [120, 62, 16, 0.1]],
    ground: "M50,188 L150,188",
  });
  for (const [x, y] of [[80, 150], [92, 132], [110, 160], [118, 138], [100, 172], [88, 116], [112, 114]]) {
    dr.path(`M${x - 2.5},${y + 2} L${x},${y - 4} L${x + 2.5},${y + 2} Z`, { fill: ink }); // thorns
  }
}

/** $5: the arrayán: two smooth, twisting cinnamon trunks with pale patches, a dense crown. */
export function arrayan(dr, ink) {
  tree(dr, ink, {
    trunk: [
      "M74,186 C68,162 86,144 78,118 C74,104 80,88 88,76 L96,80 C90,92 86,104 90,118 C98,144 82,164 88,186 Z",
      "M110,186 C116,160 104,140 112,114 C116,100 112,86 108,74 L118,72 C122,86 126,100 122,116 C116,140 128,162 124,186 Z",
    ],
    // Peeling bark: pale patches in a darker trunk.
    trunkTone: (x, y) => (Math.sin(y * 0.16 + x * 0.05) > 0.55 ? 0.06 : 0.55),
    clumps: [[70, 64, 22, 0.15], [104, 48, 24, 0.15], [136, 66, 22, 0.15], [90, 76, 18, 0.2], [120, 80, 18, 0.2]],
    ground: "M50,188 L150,188",
  });
}

/** $10: the caldén: a short, leaning, forked trunk under a wide, flat-topped crown. */
export function calden(dr, ink) {
  tree(dr, ink, {
    trunk: "M88,186 C92,166 90,146 82,128 L94,124 C100,142 104,164 112,186 Z",
    branches: ["M86,130 C74,114 58,102 36,96", "M90,126 C96,108 98,92 96,76", "M92,128 C108,112 130,100 160,94"],
    clumps: [[34, 86, 18], [66, 72, 22], [102, 66, 24], [138, 72, 22], [168, 86, 18], [84, 90, 16, 0.15], [124, 90, 16, 0.15]],
    ground: "M40,188 L160,188",
  });
}

// --- bills ----------------------------------------------------------------------------------------

/** $2000: the Instituto Malbrán: a classical front with a columned portico and pediment. */
export function malbran(dr, ink) {
  const body = rect(14, 96, 172, 62);
  const ped = "M62,98 L100,70 L138,98 Z";
  const windows = [];
  for (const x of [24, 44, 140, 160]) windows.push(rect(x, 108, 12, 16), rect(x, 134, 12, 16));
  const cols = [72, 88, 104, 120].map((x) => rect(x, 100, 8, 56));
  dr.path(body, { fill: PAPER });
  dr.engrave(body, ink, (x, y) => {
    if (windows.some((w) => dr.inside(w, x, y))) return 0.8;
    if (cols.some((c) => dr.inside(c, x, y))) return 0.05;
    if (x > 66 && x < 134) return 0.72; // shade behind the columns
    return 0.1;
  }, HLINES);
  dr.outline(body, ink);
  for (const c of cols) dr.outline(c, ink, 1.4);
  for (const w of windows) dr.outline(w, ink, 1.2);
  dr.path(ped, { fill: PAPER });
  dr.engrave(ped, ink, () => 0.32, HLINES);
  dr.outline(ped, ink);
  dr.line("M58,98 L142,98 M10,96 L62,96 M138,96 L190,96", ink, 2.4);
  dr.line("M8,160 L192,160 M4,166 L196,166", ink, 1.8);
  dr.line("M100,70 L100,58 M100,58 L112,62 L100,66", ink, 1.4);
}

/** $10000: the flag, raised by the river: three bands (the middle one paper) and its sun. */
export function bandera(dr, ink) {
  const wave = (x, k) => Math.sin((x - 62) * 0.06 + k) * 5;
  const band = (y0, y1) => {
    const top = [], bot = [];
    for (let x = 62; x <= 176; x += 4) {
      top.push(`${x},${(y0 + wave(x, 0)).toFixed(1)}`);
      bot.push(`${x},${(y1 + wave(x, 0)).toFixed(1)}`);
    }
    return `M${top.join(" L")} L${bot.reverse().join(" L")} Z`;
  };
  const bands = [band(30, 54), band(54, 78), band(78, 102)];
  dr.line("M60,190 L60,22", ink, 3.2);
  dr.circle(60, 20, 4, { fill: ink });
  bands.forEach((b, i) => {
    dr.path(b, { fill: PAPER });
    if (i !== 1) dr.engrave(b, ink, (x) => 0.5 + 0.2 * Math.sin((x - 62) * 0.06 - 1), HLINES);
    dr.outline(b, ink, 1.6);
  });
  const sx = 119, sy = 66 + wave(119, 0);
  for (let k = 0; k < 12; k++) {
    const a = (k / 12) * PI * 2;
    dr.line(`M${(sx + Math.cos(a) * 6).toFixed(1)},${(sy + Math.sin(a) * 6).toFixed(1)} L${(sx + Math.cos(a) * 10).toFixed(1)},${(sy + Math.sin(a) * 10).toFixed(1)}`, ink, 1.2);
  }
  dr.circle(sx, sy, 5, { fill: PAPER, stroke: ink, "stroke-width": 1.4 * dr.L.ln });
  // The river bank and the water.
  dr.line("M14,170 C40,164 70,166 100,170 C130,174 160,172 188,166", ink, 1.8);
  dr.line("M20,182 C40,178 60,178 80,182 C100,186 120,186 140,182 C156,178 172,178 186,180", ink, 1.4);
  dr.line("M34,194 C54,190 74,190 94,194 M110,194 C130,190 150,190 170,194", ink, 1.2);
}

/** $20000: Alberdi's birthplace: a small colonial house with a tiled roof, door and barred windows. */
export function casaAlberdi(dr, ink) {
  const wall = rect(28, 100, 144, 66);
  const roof = "M18,102 L40,78 L160,78 L182,102 Z";
  const door = arch(88, 118, 24, 48);
  const windows = [rect(44, 114, 24, 28), rect(132, 114, 24, 28)];
  dr.path(roof, { fill: PAPER });
  // Tiles: rows of short vertical strokes.
  dr.engrave(roof, ink, (x, y) => (Math.sin(x * 0.9) > 0.2 ? 0.75 : 0.25) * (y > 96 ? 1.2 : 1), HLINES);
  dr.outline(roof, ink);
  dr.path(wall, { fill: PAPER });
  dr.engrave(wall, ink, (x, y) => {
    if (dr.inside(door, x, y)) return 0.88;
    if (windows.some((w) => dr.inside(w, x, y))) return 0.75;
    return x > 160 ? 0.35 : 0.05; // the wall's shaded corner
  }, HLINES);
  dr.outline(wall, ink);
  dr.outline(door, ink, 1.6);
  for (const w of windows) dr.outline(w, ink, 1.6);
  dr.line("M50,114 L50,142 M56,114 L56,142 M62,114 L62,142 M138,114 L138,142 M144,114 L144,142 M150,114 L150,142", ink, 1.2);
  dr.line("M84,166 L116,166 L118,172 L82,172 Z", ink, 1.4);
  dr.line("M8,174 L192,174", ink, 1.8);
}

/** A headshot: head and long neck rising from the bottom, three-quarter view facing right. */
function headshot(dr, ink, { sil, ears, eye, tone, details, behind = () => {} }) {
  behind();
  for (const e of ears) {
    dr.path(e, { fill: PAPER });
    dr.engrave(e, ink, () => 0.55, HLINES);
    dr.outline(e, ink, 1.8);
  }
  dr.path(sil, { fill: PAPER });
  dr.engrave(sil, ink, (x, y) => (Math.hypot(x - eye[0], y - eye[1]) < eye[2] * 1.9 ? 0 : tone(x, y)), {
    circles: [100, -300], r0: 310, r1: 540, a0: PI / 2 - 0.4, a1: PI / 2 + 0.4, sp: 2.6,
  });
  dr.outline(sil, ink);
  details();
  dr.eye(eye[0], eye[1], eye[2], ink);
}

/** $20: a young guanaco's head and neck: tall ears, a grey muzzle, a pale throat. */
export function guanacoHead(dr, ink) {
  headshot(dr, ink, {
    sil: "M52,200 C54,168 66,138 84,116 C94,102 100,88 104,74 C106,56 120,40 140,38 C156,36 168,46 176,56 C184,64 192,70 192,80 C192,88 184,90 174,90 C164,92 154,96 148,104 C140,118 136,142 138,200 Z",
    ears: [leaf(124, 50, -2.0, 34, 7), leaf(142, 42, -1.45, 32, 7)],
    eye: [152, 58, 5],
    tone: (x, y) => {
      if (ell(x, y, 140, 150, 16, 70) < 1) return 0.06; // pale throat
      if (x > 172) return 0.4; // grey muzzle
      return 0.6 + 0.3 * clamp(ell(x, y, 112, 110, 70, 90)) ** 3;
    },
    details: () => {
      dr.circle(186, 76, 2, { fill: ink }); // nostril
      dr.line("M178,86 C182,88 186,87 190,84", ink, 1.4); // mouth
      dr.line("M126,40 C128,46 130,50 134,52", ink, 1); // inner ear
    },
  });
}

/** $100: a young taruca buck's head and neck: short forked antlers, big ears, a white throat. */
export function tarucaHead(dr, ink) {
  headshot(dr, ink, {
    sil: "M56,200 C58,170 70,140 88,120 C98,106 104,92 108,80 C110,62 124,48 142,46 C156,44 168,52 174,62 C180,70 186,76 184,84 C182,90 174,92 166,92 C158,94 152,98 148,106 C140,120 136,146 138,200 Z",
    ears: [leaf(124, 58, -2.45, 38, 12), leaf(148, 52, -1.0, 36, 12)],
    eye: [154, 66, 5],
    // Two antlers, each a stem that forks into two tines (the taruca's simple fork).
    behind: () => {
      dr.line("M134,52 C130,40 128,30 124,20 M128,32 C122,28 116,26 110,26", ink, 4.6);
      dr.line("M146,50 C148,38 150,28 150,16 M149,30 C154,24 160,20 166,18", ink, 4.6);
    },
    tone: (x, y) => {
      if (ell(x, y, 142, 132, 16, 34) < 1) return 0.04; // white throat patch
      if (x > 170 && y > 74) return 0.35; // pale muzzle
      return 0.55 + 0.3 * clamp(ell(x, y, 114, 116, 70, 90)) ** 3;
    },
    details: () => {
      dr.ellipse(182, 86, 4, 3, { fill: ink }); // nose
      dr.line("M120,48 C126,56 130,62 132,68 M150,40 C154,48 156,54 156,60", ink, 1.1); // inside the ears
    },
  });
}

// Writes Moneditas' sound effects and music into src/sound (committed; Godot imports them).
//   node tools/sound/build.mjs
// Coins clink like small metal, bills flick like paper; both rise in pitch with the piece. The music
// is a plucked 6/8 loop with a chacarera's bounce (bass on beats one and four, strummed offbeats).
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { RATE, tone, noise, pluck, envelope, mix, loopFold, normalize, wav } from "../../addons/churrinche_kit/sound/synth.mjs";

const out = join(dirname(fileURLToPath(import.meta.url)), "../../src/sound");
mkdirSync(out, { recursive: true });
const hz = (midi) => 440 * Math.pow(2, (midi - 69) / 12);
const finish = (s, peak, release = 0.03) => normalize(envelope(s, { attack: 0.002, release }), peak);
const FIRST_BILL = 9;

/** A sine that dies away fast (a struck, small piece of metal). */
function ping(freq, dur, gain, decay) {
  const s = tone({ freq, dur, gain });
  for (let i = 0; i < s.length; i++) s[i] *= Math.exp((-decay * i) / RATE);
  return s;
}

/** A coin: a few inharmonic partials, like a small metal disc. */
function clink(freq) {
  return mix(0.35, [
    [ping(freq, 0.35, 0.6, 14), 0],
    [ping(freq * 2.76, 0.25, 0.3, 22), 0],
    [ping(freq * 5.4, 0.15, 0.15, 30), 0],
  ]);
}

/** A bill: a short paper flick (noise) over a soft pluck that sets the pitch. */
function flick(freq, seed) {
  return mix(0.3, [
    [envelope(noise({ dur: 0.06, seed, gain: 0.35 }), { attack: 0.004, release: 0.05 }), 0],
    [pluck({ freq, dur: 0.3, seed: seed + 1, gain: 0.5, damping: 0.99 }), 0.01],
  ]);
}

const effects = {
  // A soft wooden shuffle.
  slide: finish(envelope(noise({ dur: 0.07, seed: 3, gain: 0.25 }), { attack: 0.01, release: 0.05 }), 0.3, 0.04),
  // Two bright pings, a fifth apart.
  discover: finish(mix(0.45, [[clink(hz(84)), 0], [clink(hz(91)), 0.09]]), 0.45, 0.08),
  // Three falling plucks.
  over: finish(mix(1.0, [72, 67, 64].map((m, i) => [pluck({ freq: hz(m), dur: 0.6, seed: 20 + i, damping: 0.996 }), i * 0.18])), 0.6, 0.12),
  // A firework: a soft low thump, then a sparse crackle (one per burst on the win).
  pop: finish(mix(0.4, [
    [envelope(tone({ freq: 150, freqEnd: 55, dur: 0.14, gain: 0.8 }), { release: 0.08 }), 0],
    ...Array.from({ length: 14 }, (_, k) => [
      envelope(noise({ dur: 0.008, seed: 40 + k, gain: 0.5 * Math.pow(0.86, k) }), { attack: 0.001, release: 0.004 }),
      0.05 + k * 0.021 + ((k * 7) % 5) * 0.004,
    ]),
  ]), 0.55, 0.05),
  // A plucked phrase up A major, ending on a coin's ping.
  win: finish(mix(1.4, [
    ...[69, 73, 76, 81].map((m, i) => [pluck({ freq: hz(m), dur: 0.8, seed: 10 + i, damping: 0.997 }), i * 0.14]),
    [clink(hz(93)), 0.56],
  ]), 0.7, 0.15),
};
// merge_t: the sound of making tier t (2..17), a semitone higher per tier within coins and bills.
for (let t = 2; t <= 17; t++) {
  effects[`merge_${t}`] = t < FIRST_BILL
    ? finish(clink(hz(76 + (t - 2) * 2)), 0.5, 0.05)
    : finish(flick(hz(57 + (t - FIRST_BILL) * 2), 60 + t), 0.5, 0.05);
}

// Music: eight bars of 6/8 at 72 dotted-quarter bpm (an eighth is 5/18 s): Am Am Dm E Am G C E.
const CHORDS = [
  [45, 57, 60, 64], [45, 57, 60, 64], [50, 57, 62, 65], [40, 56, 59, 64],
  [45, 57, 60, 64], [43, 55, 59, 62], [48, 55, 60, 64], [40, 56, 59, 64],
];
const EIGHTH = 5 / 18, BAR = 6 * EIGHTH, LOOP = CHORDS.length * BAR;
const parts = [];
let seed = 100;
CHORDS.forEach(([bass, ...up], bar) => {
  const t0 = bar * BAR;
  // Bass on one and four.
  parts.push([pluck({ freq: hz(bass), dur: 1.4, seed: seed++, gain: 0.6, damping: 0.997 }), t0]);
  parts.push([pluck({ freq: hz(bass + 7), dur: 1.0, seed: seed++, gain: 0.45, damping: 0.997 }), t0 + 3 * EIGHTH]);
  // Strummed chords on the offbeats (2, 3, 5, 6), lighter on the second of each pair.
  for (const [k, g] of [[1, 0.26], [2, 0.18], [4, 0.26], [5, 0.18]]) {
    up.forEach((m, j) => parts.push([pluck({ freq: hz(m), dur: 0.5, seed: seed++, gain: g, damping: 0.993 }), t0 + k * EIGHTH + j * 0.012]));
  }
});
const music = normalize(loopFold(mix(LOOP + 1.5, parts), Math.round(LOOP * RATE)), 0.5);

for (const [name, s] of Object.entries({ ...effects, music })) writeFileSync(join(out, `${name}.wav`), wav(s));
console.log(`wrote ${Object.keys(effects).length + 1} sounds to src/sound`);

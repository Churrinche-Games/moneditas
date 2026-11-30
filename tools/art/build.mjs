// Writes the pieces' SVGs into src/pieces/art (committed; Godot imports them).
//   node tools/art/build.mjs
// Reproducible: the same scripts always write byte-identical files.
import { mkdirSync, writeFileSync, readdirSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { FULL, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { PIECES, pieceSvg } from "./pieces.mjs";

const out = join(dirname(fileURLToPath(import.meta.url)), "../../src/pieces/art");
mkdirSync(out, { recursive: true });
for (const f of readdirSync(out)) if (f.endsWith(".svg")) rmSync(join(out, f));

PIECES.forEach(({ id }, i) => {
  for (const [name, level] of [["simple", SIMPLE], ["full", FULL]]) {
    writeFileSync(join(out, `${id}-${name}.svg`), pieceSvg(i, level));
  }
});
console.log(`wrote ${readdirSync(out).filter((f) => f.endsWith(".svg")).length} SVGs to src/pieces/art`);

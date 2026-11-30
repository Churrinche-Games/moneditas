# Moneditas Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build Moneditas, an endless 4×4 merge game of Argentine coins and bills with an album of sourced facts, up to a release candidate.

**Architecture:** Pure logic in `RefCounted` scripts (board, state, progress, money, swipe), tested first with GUT. Thin Godot screens draw that state and animate it. Art and sound come from Node scripts whose outputs are committed. Bichoku (`~/src/bichoku`) is the reference for every pattern named here; read the named Bichoku file before writing its counterpart.

**Tech Stack:** Godot 4.7.2, GDScript (static typing), GUT, gdtoolkit; Node 26 for the art and sound scripts (kit `engraving.mjs`, `synth.mjs`).

**Spec:** `docs/superpowers/specs/2026-11-30-moneditas-design.md` (portfolio: `~/src/game-kit/docs/superpowers/specs/2026-11-21-portfolio-design.md`).

## Global Constraints

- `tools/check.sh` passes at the end of every task (import, GUT, shell tests, lint, format).
- TDD: failing test first, watch it fail, then minimal code.
- Static typing everywhere; pure logic in `RefCounted` scripts under `src/<feature>/`, tests in `tests/<feature>/`.
- Never edit `addons/churrinche_kit`, `addons/gut` or the kit's skills here; kit changes go in `~/src/game-kit`, get a tag, then `~/src/game-kit/tools/sync-kit.sh <tag> .`.
- Interface text in rioplatense Spanish (voseo) and English, in `src/i18n/strings.csv`.
- 17 tiers; values in cents: `[5, 10, 25, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 1000000, 2000000]`. Win tier 11 ($100).
- Spawn: tier 1 (5¢) 90%, tier 2 (10¢) 10%. A new game starts with two pieces.
- Pieces: no portraits, no real layouts, seals or security features; value is Godot text, not part of the drawing.
- Play build (`KitGameInfo.store() != &"itch"`) shows no donation links or wording.
- Commits as `10248860+juansturla@users.noreply.github.com` (already set); no AI attribution; commit to `main`; never push.

## Review Focus

1. **Three or four equal pieces in a row** (e.g. `[1,1,1,1]` left → `[2,2,0,0]`, `[1,1,1,0]` left → `[2,1,0,0]`): each piece merges at most once, nearest the wall first. Tests in Task 2.
2. **A move that changes nothing** spawns nothing, scores nothing, plays no sound and saves nothing. Tests in Tasks 2, 3, 9.
3. **The app closed mid-animation or in the background** loses nothing: state is saved after every move from the logic, never from the tween's end. Test in Task 9.
4. **A save from a broken or older file** (wrong cell count, tiers outside 1..17, unknown keys) loads as a new game and keeps the album. Tests in Task 4.
5. **The win after a reload or a second game** never fires twice: `won_ever` is saved before the celebration shows. Tests in Tasks 3 and 9.

---

### Task 1: Kit v0.7.0 — More games and fireworks

Work in `~/src/game-kit`. Both modules are generic; neither knows about Moneditas.

**Files:**
- Create: `addons/churrinche_kit/info/kit_games.gd`, `addons/churrinche_kit/ui/kit_fireworks.gd`
- Modify: `addons/churrinche_kit/info/kit_pages.gd` (add `more_games`), `addons/churrinche_kit/i18n/kit_strings.csv` (`KIT_MORE_GAMES`, `KIT_MORE_GAMES_ON_PLAY`, `KIT_MORE_GAMES_ON_ITCH`), `addons/churrinche_kit/kit_version.gd` (`0.7.0`), `docs/studio-todo.md` (Bichoku: switch to `KitFireworks` and add More games on its next kit sync)
- Test: `tests/info/test_kit_games.gd`, `tests/info/test_kit_pages.gd` (extend), `tests/ui/test_kit_fireworks.gd`

**Interfaces:**
- Produces:
  - `KitGames.ALL: Array[Dictionary]`, each `{"slug": String, "name": String, "play_url": String, "itch_url": String, "released": bool}`. Entries: Bichoku (`released` true, play `https://play.google.com/store/apps/details?id=com.churrinche.bichoku`, itch `https://churrinche-games.itch.io/bichoku`); Moneditas (`released` false, URLs by the same patterns).
  - `static func KitGames.listed(current_slug: String, build_store: StringName) -> Array[Dictionary]`: released games except the current one, each `{"name", "url"}` with the itch URL in itch builds and the Play URL otherwise.
  - `static func KitPages.has_more_games(current_slug: String, build_store: StringName) -> bool` and `static func KitPages.more_games(sheet: KitSheet, current_slug: String, build_store: StringName) -> void` (title + one `add_link` per game).
  - `KitFireworks extends Control`: `_init(inks: Array[Color], seed_value: int = 0)`, `signal burst(index: int)`, `static func length() -> float`, `func advance(dt: float) -> void`; frees itself after `length()`; `MOUSE_FILTER_IGNORE`. A port of `~/src/bichoku/src/screen/fireworks.gd` with the inks passed in instead of read from Bichoku's animals.

- [ ] **Step 1: Write failing tests**: `test_listed_hides_current_and_unreleased` (`listed("moneditas", &"play")` is exactly `[{"name": "Bichoku", "url": <play url>}]`; `listed("bichoku", &"play")` is empty while Moneditas is unreleased); `test_listed_uses_itch_urls_in_itch_builds`; `test_more_games_sheet_has_a_link_per_game`; port Bichoku's `tests/screen/test_fireworks.gd` to `KitFireworks` (bursts emitted in order, frees itself after `length()`, ignores the mouse, burst colours come from the given inks).
- [ ] **Step 2: Run** `tools/check.sh`. Expected: the new tests fail (missing classes).
- [ ] **Step 3: Implement** `kit_games.gd`, `KitPages.more_games`, `kit_fireworks.gd`, the strings (es: "Más juegos" / en: "More games").
- [ ] **Step 4: Run** `tools/check.sh`. Expected: `== all checks passed`.
- [ ] **Step 5: Commit, tag, sync**

```bash
git commit -am "Kit v0.7.0: More games and KitFireworks" && git tag v0.7.0
cd ~/src/moneditas && ~/src/game-kit/tools/sync-kit.sh v0.7.0 . && tools/check.sh && git add -A && git commit -m "Sync kit v0.7.0"
```

### Task 2: Pieces, money and the board rules

**Files:**
- Create: `src/pieces/pieces.gd`, `src/pieces/money.gd`, `src/game/board.gd`
- Test: `tests/pieces/test_pieces.gd`, `tests/pieces/test_money.gd`, `tests/game/test_board.gd`

**Interfaces:**
- Produces:
  - `Pieces` (class_name): `const COUNT := 17`, `const WIN_TIER := 11`, `const FIRST_BILL := 9`, `const IDS: Array[String]` = `["c5", "c10", "c25", "c50", "p1", "p2", "p5", "p10", "b20", "b50", "b100", "b200", "b500", "b1000", "b2000", "b10000", "b20000"]`, `static func value_cents(tier: int) -> int`, `static func is_bill(tier: int) -> bool`, `static func label(tier: int) -> String` ("5¢", "25¢", "$1", "$100", "$20000", the same in both languages), `static func ink(tier: int) -> Color` (placeholder greys until Task 5).
  - `Money` (class_name): `static func format(cents: int, lang: String) -> String`. es: `"$ 1.234,50"`, `"$ 0,10"`; en: `"$1,234.50"`, `"$0.10"`. Always two decimals.
  - `Board` (class_name): cells are `PackedInt32Array` of 16, index `row * 4 + col`, 0 empty, else tier 1..17. `const SIZE := 4`, directions `Vector2i.LEFT/RIGHT/UP/DOWN`.
    - `static func slide(cells: PackedInt32Array, dir: Vector2i) -> Board.Move`, where inner class `Move` has `cells: PackedInt32Array`, `moved: bool`, `gained_cents: int`, `steps: Array[Dictionary]` (`{"from": int, "to": int}` for every piece that travels, both pieces of a merge included), `merges: Array[Dictionary]` (`{"cell": int, "tier": int}` per new piece).
    - `static func can_move(cells: PackedInt32Array) -> bool`.
    - `static func spawn(cells: PackedInt32Array, rng: RandomNumberGenerator) -> Dictionary`: `{"cell": int, "tier": int}` on a random empty cell (`rng.randf() < 0.9` → tier 1, else 2); `{}` when full. Does not mutate `cells`.

- [ ] **Step 1: Write failing tests**
  - `test_values_and_labels`: `value_cents(1) == 5`, `value_cents(11) == 10000`, `value_cents(17) == 2000000`; `label(3) == "25¢"`, `label(5) == "$1"`, `label(17) == "$20000"`; `is_bill(8) == false`, `is_bill(9) == true`.
  - `test_money_format`: the four strings above, plus `format(2000000, "es") == "$ 20.000,00"`.
  - `test_slide_left_merges_pairs_once`: row `[1,1,1,1]` → `[2,2,0,0]`, `gained_cents == 20`; `[1,1,1,0]` → `[2,1,0,0]`; `[2,1,1,0]` → `[2,2,0,0]` (no chain merge); `[0,0,0,1]` → `[1,0,0,0]` with one step `{from:3,to:0}`.
  - `test_slide_each_direction` on a 4×4 fixture: RIGHT, UP, DOWN give the mirrored results.
  - `test_no_change_is_not_moved`: `[1,2,3,4]` in every row, LEFT → `moved == false`, `gained_cents == 0`, `steps` empty.
  - `test_merge_reports_new_tier`: `[10,10,0,0]` LEFT → `merges == [{"cell": 0, "tier": 11}]`, `gained_cents == 10000`.
  - `test_top_tier_never_merges_past_17`: `[17,17,0,0]` does not merge (17 is the last tier; the cells stay `[17,17,0,0]`).
  - `test_can_move`: full board with no equal neighbours → false; one equal neighbour pair → true; any empty → true.
  - `test_spawn_odds_and_place`: with a seeded rng over 10000 spawns, tier 2 share is between 0.08 and 0.12; spawn on a full board returns `{}`; spawned cell is always empty.
- [ ] **Step 2: Run** `tools/check.sh`. Expected: FAIL (missing classes).
- [ ] **Step 3: Implement** the three scripts. `slide` works on one line at a time: read the 4 indices of each row/column from the wall outward, compact, merge equal neighbours once (skipping tier 17), compact again.
- [ ] **Step 4: Run** `tools/check.sh`. Expected: all pass.
- [ ] **Step 5: Commit** `git add src tests && git commit -m "Pieces, money format and board rules"`

### Task 3: Game state and progress

**Files:**
- Create: `src/game/game_state.gd`, `src/game/progress.gd`
- Test: `tests/game/test_game_state.gd`, `tests/game/test_progress.gd`

**Interfaces:**
- Consumes: `Board`, `Pieces` (Task 2).
- Produces:
  - `GameState`: `cells: PackedInt32Array`, `score_cents: int`, `over: bool`, `seed: int`, `rng_state: int`. `static func new_game(seed_value: int) -> GameState` (two spawned pieces). `func move(dir: Vector2i) -> GameState.Turn`, inner class `Turn` with `move: Board.Move`, `spawned: Dictionary` (`{}` when nothing moved). Moving updates `cells`, adds `gained_cents`, spawns, sets `over` when `not Board.can_move(cells)`. The rng continues from `rng_state` so a reloaded game spawns the same as the uninterrupted one. `func tiers_present() -> Array[int]`.
  - `Progress`: `found: Array[int]` (sorted tiers), `won_ever: bool`, `best_cents: int`. `func record(state: GameState) -> Array[int]` adds every tier on the board not yet found and returns them in ascending order. `func take_win() -> bool` true only the first time `Pieces.WIN_TIER in found` and not `won_ever`; it sets `won_ever`. `func record_score(cents: int) -> bool` true on a new best.

- [ ] **Step 1: Write failing tests**
  - `test_new_game_has_two_pieces_of_tier_1_or_2`.
  - `test_move_that_changes_nothing_spawns_nothing`: `turn.spawned == {}`, score unchanged, cells unchanged.
  - `test_move_adds_score_and_spawns_one`.
  - `test_reload_continues_the_same_spawns`: play 20 moves on A; copy A's fields into B after move 10; moves 11–20 give identical cells.
  - `test_over_when_no_move_left`.
  - `test_record_returns_new_tiers_once`: first record of a board with tiers 1,2 returns `[1, 2]`; recording again returns `[]`.
  - `test_take_win_fires_once`: found contains 11 → `take_win()` true, then false; a new `Progress` with `won_ever = true` returns false.
  - `test_record_score_keeps_best`.
- [ ] **Step 2: Run** `tools/check.sh`. Expected: FAIL.
- [ ] **Step 3: Implement** both scripts.
- [ ] **Step 4: Run** `tools/check.sh`. Expected: all pass.
- [ ] **Step 5: Commit** `git commit -m "Game state and progress"`

### Task 4: Save store

**Files:**
- Create: `src/game/game_store.gd`
- Test: `tests/game/test_game_store.gd`

**Interfaces:**
- Consumes: `GameState`, `Progress`, kit `SaveStore`.
- Produces: `GameStore` modelled on `~/src/bichoku/src/game/game_store.gd`, path `user://moneditas.json`, `VERSION := 1`. `DEFAULT_SETTINGS := {"language": "", "music": true, "effects": true, "muted": false}`. Methods: `save_game(s: GameState)`, `load_game() -> GameState` (null when missing, `cells.size() != 16`, any tier outside 0..17, or `over`), `clear_game()`, `save_progress(p: Progress)`, `load_progress() -> Progress`, `settings() -> Dictionary`, `set_setting(key: String, value: Variant)`, `static func needs_confirm_to_discard(s: GameState) -> bool` (false when `over` or `score_cents == 0`).

- [ ] **Step 1: Write failing tests**: round trips for game and progress; `test_broken_game_loads_null_but_keeps_progress` (write a file with 15 cells and a valid progress → `load_game()` null, `load_progress().found` intact); `test_tier_out_of_range_loads_null`; `test_settings_defaults_fill_missing_keys`; `test_confirm_only_with_score`.
- [ ] **Step 2: Run** `tools/check.sh`. Expected: FAIL.
- [ ] **Step 3: Implement** `game_store.gd`.
- [ ] **Step 4: Run** `tools/check.sh`. Expected: all pass.
- [ ] **Step 5: Commit** `git commit -m "Save store"`

### Task 5: Piece art — checkpoint 1 with Juan

**Files:**
- Create: `tools/art/pieces.mjs` (17 entries `{id, ink, draw(dr, ink)}` in `Pieces.IDS` order), `tools/art/build.mjs` (port of Bichoku's, writing `src/pieces/art/<id>-full.svg` and `<id>-simple.svg`), `tools/art/contact_sheet.gd` (port of Bichoku's: all pieces at 200, 80, 56, 40 px)
- Modify: `src/pieces/pieces.gd` (`ink(tier)` returns the real inks via a `const _INKS` list)
- Test: `tests/tools/test_art.sh` (port of Bichoku's: reproducible build, 17 × 2 files, each SVG uses only `#f1e6d6`, `none` and its own ink, inks match `_INKS`)

**Interfaces:**
- Produces: `src/pieces/art/<id>-full.svg` and `<id>-simple.svg` for every id in `Pieces.IDS`; `Pieces.texture(tier: int, full: bool) -> Texture2D` (preloaded table).

Shapes: coins are a circle with a double rim and the motif inside; bills are a 2:1 rectangle with a plain border, the motif left of centre and an empty area on the right where the value label is drawn. Motifs per the spec's table; bills' animals as young animals in the portfolio's chibi engraving style (reuse the guanaco, cóndor, ballena, yaguareté and hornero construction ideas from `~/src/bichoku/tools/art/animals.mjs`, redrawn to fit the bill). Before drawing $2000, $10000 and $20000, look up what each bill shows (no portraits) and pick a symbol to propose. Coins get metal-like inks (bronze, brass, steel); bills inks inspired by their colours.

- [ ] **Step 1: Write the failing shell test** `tests/tools/test_art.sh`. Run `tools/check.sh`: FAIL (no art).
- [ ] **Step 2: Draw** the 17 pieces and the build script; run `node tools/art/build.mjs`.
- [ ] **Step 3: Run** `tools/check.sh`. Expected: all pass.
- [ ] **Step 4: Checkpoint:** render the contact sheet (`$GODOT --path . -s tools/art/contact_sheet.gd`) and show it to Juan with the motif proposals for $2000, $10000, $20000 and the inks. **Wait for his OK**; revise until approved and log the decisions in the spec's "Decided with Juan".
- [ ] **Step 5: Commit** `git commit -m "Piece art"`

### Task 6: Album research — Juan double-checks

**Files:**
- Create: `docs/album-sources.md`
- Modify: `src/i18n/strings.csv` (keys `PIECE_<ID>_NAME`, `PIECE_<ID>_MOTIF`, `PIECE_<ID>_CARD` per id, es and en)

For each of the 17 pieces, using web search: which design (per the spec's rule: one that circulated, best motif), the year it came out, and what it bought then in everyday items (an alfajor, a bus ticket, a newspaper, a coffee), each with a source URL and the date read. Choose which cards (a few, not most) get a "Hoy: …" line. The card text is at most 3 short lines.

- [ ] **Step 1: Research** and write `docs/album-sources.md`: one table row per piece (design, year, item and price then, source, "hoy" yes/no) plus the drafted es/en text.
- [ ] **Step 2: Checkpoint:** send Juan the table. **Wait for his corrections**; apply them.
- [ ] **Step 3: Write the strings** into `strings.csv`; add `test_every_piece_has_card_texts` to `tests/pieces/test_pieces.gd` (every `PIECE_*` key exists and is non-empty in es and en). Run `tools/check.sh`: all pass.
- [ ] **Step 4: Commit** `git commit -m "Album texts and sources"`

Tasks 7–10 may use placeholder card texts while Task 6 waits on Juan.

### Task 7: Swipe input

**Files:**
- Create: `src/screen/swipe.gd`
- Test: `tests/screen/test_swipe.gd`

**Interfaces:**
- Produces: `Swipe` (class_name): `const MIN_DISTANCE := 48.0` (canvas units). `static func direction(delta: Vector2) -> Vector2i`: the dominant axis's direction, `Vector2i.ZERO` when `delta.length() < MIN_DISTANCE` or when neither axis is at least 1.5× the other. `static func key_direction(keycode: Key) -> Vector2i`: arrows and WASD; else ZERO.

- [ ] **Step 1: Write failing tests**: `(100, 10)` → RIGHT, `(-5, -90)` → UP, `(20, 20)` → ZERO, `(30, 0)` → ZERO, `(80, 60)` → ZERO; `KEY_A` → LEFT, `KEY_DOWN` → DOWN, `KEY_X` → ZERO.
- [ ] **Step 2: Run** `tools/check.sh`: FAIL. **Step 3: Implement.** **Step 4: Run**: pass.
- [ ] **Step 5: Commit** `git commit -m "Swipe and key directions"`

### Task 8: Board view with animations

**Files:**
- Create: `src/board/board_view.gd`
- Test: `tests/board/test_board_view.gd`

**Interfaces:**
- Consumes: `Board.Move`, `Pieces.texture`, `Pieces.label`.
- Produces: `BoardView extends Control`: `func show_cells(cells: PackedInt32Array) -> void` (no animation), `func play_turn(turn: GameState.Turn) -> void` (slides along `steps` over `SLIDE_TIME := 0.1` s, then pops each merge with a scale bounce 1.0→1.15→1.0 over `POP_TIME := 0.12` s, then fades in the spawn), `func cell_rect(cell: int) -> Rect2`, `func is_animating() -> bool`, `signal turn_shown`. A new `play_turn` while animating snaps the previous turn to its end first. Paper board `#f1e6d6`, cells on a slightly darker paper `#e3d2ba` (Bichoku's), the piece texture (full detail) inside each cell with the value label in the bill's empty area or under the coin's motif, in the piece's ink.

- [ ] **Step 1: Write failing tests**: `test_cell_rects_tile_the_square` (16 rects, equal size, inside the view); `test_show_cells_draws_without_animating`; `test_play_turn_finishes_and_emits` (advance the tween by 1 s, `turn_shown` emitted, `is_animating()` false); `test_second_turn_snaps_the_first`.
- [ ] **Step 2: Run** `tools/check.sh`: FAIL. **Step 3: Implement** (`game-feel` skill for the easing). **Step 4: Run**: pass.
- [ ] **Step 5: Commit** `git commit -m "Board view"`

### Task 9: Game screen

**Files:**
- Create: `src/screen/game_screen.gd`, `src/screen/game_screen.tscn`, `src/screen/discovery_toast.gd`
- Modify: `src/main/main.tscn` (instance the game screen), `src/i18n/strings.csv` (UI strings), `project.godot` if a translation entry is needed
- Test: `tests/screen/screen_test_base.gd` (port of Bichoku's), `tests/screen/test_game_screen.gd`, `tests/screen/test_settings_sheet.gd`, `tests/screen/test_back_and_safe_area.gd`

**Interfaces:**
- Consumes: everything above; kit `KitTheme`, `KitSheet`, `KitPages` (About, licenses, feedback, support, more games with slug `"moneditas"`), `KitLanguage`, `KitMobile`, `KitFireworks`, `KitGameInfo`.
- Produces: `GameScreen extends Control` with `var store_path: String`, test hooks `settings_button() -> Button`, `sound_button() -> Button`, `album_button() -> Button`, `new_game_button() -> Button`, `board() -> BoardView`, `state() -> GameState`, `swipe(dir: Vector2i) -> void`, `layout_parts() -> Dictionary` (Rect2 per part, as Bichoku's).

Layout as the spec's Screen sketch: header (title, 🔊, ⚙), score and best in `Money.format`, album row "Álbum 9/17", the square board as large as fits, "Juego nuevo". A new game records its two pieces in the progress too (the 5¢ enters the album the first time it appears). The best score is updated after every turn, not only at game over. Order of a turn: `state.move` → if not moved, stop → `progress.record` → `store.save_game` + `save_progress` → board animation, sound, then discovery toasts (one per new tier, queued, about 3 s each, tap opens the card sheet) → if `progress.take_win()`: save progress, fireworks with the piece inks, the $100 card with "¡Ganaste!" and "Seguir jugando" → if `over`: game over sheet (score, best, "Jugar de nuevo"), record best.

- [ ] **Step 1: Write failing tests** (screen tests, following Bichoku's `tests/screen/`): `test_swipe_that_changes_nothing_saves_nothing` (file mtime/contents unchanged); `test_state_is_saved_before_animation_ends` (swipe, then read a fresh `GameStore` immediately: the cells match); `test_new_piece_shows_a_toast_and_tap_opens_card`; `test_win_shows_once_across_reload` (save a board with two tier-10 pieces adjacent, swipe to merge, win sheet open; reload the screen, make another $100: no win sheet); `test_game_over_sheet_and_best_score`; `test_new_game_asks_when_score_above_zero`; `test_settings_has_more_games_and_no_support_on_play`; `test_back_closes_sheet_then_asks_to_leave`; `test_layout_fits_at_sizes` for Bichoku's `SIZES` (nothing overlaps, everything inside the safe rect, board square).
- [ ] **Step 2: Run** `tools/check.sh`: FAIL. **Step 3: Implement** the screen, toast and strings. **Step 4: Run**: pass.
- [ ] **Step 5: Run the game** (`$GODOT --path .`) and play until a $1 coin appears; check the toast, sounds silent for now, layout. **Step 6: Commit** `git commit -m "Game screen"`

### Task 10: Album screen

**Files:**
- Create: `src/screen/album_view.gd`
- Modify: `src/screen/game_screen.gd` (album button opens it; back closes it)
- Test: `tests/screen/test_album.gd`

**Interfaces:**
- Consumes: `Progress.found`, `Pieces`, the `PIECE_*` strings.
- Produces: `AlbumView extends Control`: `func show_progress(found: Array[int]) -> void`, `func slot(tier: int) -> Control`, `signal card_requested(tier: int)`; `static func open_card(sheet: KitSheet, tier: int) -> void` (image large, `PIECE_<ID>_NAME · PIECE_<ID>_MOTIF`, `PIECE_<ID>_CARD`), used by the toast and the win too.

17 slots in tier order in a grid that fits the column (4 or 5 per row; simple detail if a slot is 40 px or less); a missing piece shows its outline shape (circle or rectangle) and "?"; title "Álbum 9/17".

- [ ] **Step 1: Write failing tests**: `test_missing_slots_show_question_mark`; `test_found_slot_opens_card_with_its_texts`; `test_missing_slot_does_nothing_on_tap`; `test_album_fits_at_sizes`.
- [ ] **Step 2: Run**: FAIL. **Step 3: Implement.** **Step 4: Run**: pass.
- [ ] **Step 5: Commit** `git commit -m "Album"`

### Task 11: Sound

**Files:**
- Create: `tools/sound/build.mjs` (port of Bichoku's), `src/sound/*.wav`
- Modify: `src/screen/game_screen.gd`
- Test: `tests/tools/test_sound.sh` (port: reproducible, every effect exists), `tests/screen/test_sounds.gd`

Effects: `slide`, `merge_1` … `merge_17` (a coin clink for coins, a paper flick for bills, pitch rising with the tier), `discover`, `over`, `win`, `pop`. Music: one short loop with a chacarera or zamba feel, different from Bichoku's. Mute button and switches as Bichoku.

- [ ] **Step 1: Write failing tests**: `test_merge_plays_its_tier` (merging two tier 3 plays `merge_4`, via `KitSound.played`); `test_no_sound_when_nothing_moves`; `test_mute_silences_both`; the shell test.
- [ ] **Step 2: Run**: FAIL. **Step 3: Implement.** **Step 4: Run**: pass.
- [ ] **Step 5: Commit** `git commit -m "Sound"`

### Task 12: Release candidate

**Files:**
- Create: `tools/art/brand.mjs`, `src/brand/*` (icon, adaptive layers, monochrome, feature graphic, sound-on/off: ports of Bichoku's with a Moneditas subject, e.g. a coin and a bill), `tools/art/render_store.gd`, `tools/shots/screenshots.gd`, `tools/store.sh`, `tests/release/test_store_assets.sh`, `docs/store/` (listing texts es-419, en-US), `docs/privacy-policy.md`, `docs/release-checklist.md` (all ports of Bichoku's)
- Modify: `export_presets.cfg` (icons), `game_info.cfg` (feedback email `churrinchegames@gmail.com`), `tests/tools/test_art.sh` (brand checks)

- [ ] **Step 1: Port the brand and store tests** from Bichoku; run `tools/check.sh`: FAIL.
- [ ] **Step 2: Draw the brand art, write listing texts and the privacy policy.** Show Juan the icon and feature graphic; wait for his OK.
- [ ] **Step 3: Run** `tools/check.sh` and `tools/store.sh`: pass. Run `tools/export.sh web` and `tools/export.sh aab`: both build.
- [ ] **Step 4: Commit** `git commit -m "Release candidate: brand, store and policy"`, then hand Juan the release checklist (Play app, closed test, itch.io page, GitHub repo, privacy page on the site).

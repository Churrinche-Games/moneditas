extends RefCounted
## The gameplay clip's script: a board well into a game, swipes at fixed times that each merge,
## the top row climbing $10 → $20 → $50 → $100, the win, the album, and captions for a muted
## autoplay.
## The spawned pieces come from SEED, so the clip is the same on every run.

const SEED := 2026
## Rows top to bottom. The top row waits for a $10 coin; the rows under it are ready to merge.
const START: Array[int] = [7, 8, 9, 10, 6, 6, 3, 3, 1, 1, 2, 2, 2, 1, 1, 0]
## Seconds from the clip's start, and the swipe made then.
const SWIPES: Array[Dictionary] = [
	{"at": 0.6, "dir": Vector2i.LEFT},
	{"at": 2.6, "dir": Vector2i.LEFT},
	{"at": 4.8, "dir": Vector2i.UP},
	{"at": 7.0, "dir": Vector2i.RIGHT},
	{"at": 9.2, "dir": Vector2i.RIGHT},
	{"at": 11.4, "dir": Vector2i.RIGHT},
]
## The win's card closes once its fireworks are over, and the album opens on the new $100 bill.
const CLOSE_WIN_AT := 15.4
const OPEN_ALBUM_AT := 16.2
const LENGTH := 20.0
## "low" captions sit in the album's empty middle, clear of its title.
const CAPTIONS: Array[Dictionary] = [
	{"from": 0.0, "to": 5.6, "es": "Juntá dos iguales", "en": "Merge two of a kind"},
	{"from": 5.8, "to": 11.4, "es": "De monedas a billetes", "en": "From coins to bills"},
	{
		"from": 16.6,
		"to": LENGTH,
		"es": "Completá el álbum",
		"en": "Complete the album",
		"low": true,
	},
]
## The album before the clip: every piece up to the $50 bill, so the $100 is the first win.
const FOUND: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
const SCORE_CENTS := 41235
const BEST_CENTS := 98760


static func start_state() -> GameState:
	var s := GameState.new_game(SEED)
	s.cells = PackedInt32Array(START)
	s.score_cents = SCORE_CENTS
	return s


## Every swipe's turn, from the start.
static func play() -> Array[GameState.Turn]:
	var s := start_state()
	var out: Array[GameState.Turn] = []
	for swipe: Dictionary in SWIPES:
		out.append(s.move(swipe.dir))
	return out


## The caption on screen at time t; {} between captions.
static func caption_at(t: float) -> Dictionary:
	for c: Dictionary in CAPTIONS:
		if t >= float(c.from) and t < float(c.to):
			return c
	return {}

class_name Pieces
extends RefCounted
## The 17 pieces, from the 5-centavo coin to the $20000 bill. Tier n plays the role of 2ⁿ in 2048;
## tier 0 is an empty cell.

const COUNT := 17
## The $100 bill: as hard to make as the 2048 tile.
const WIN_TIER := 11
const FIRST_BILL := 9
const IDS: Array[String] = [
	"c5",
	"c10",
	"c25",
	"c50",
	"p1",
	"p2",
	"p5",
	"p10",
	"b20",
	"b50",
	"b100",
	"b200",
	"b500",
	"b1000",
	"b2000",
	"b10000",
	"b20000"
]
const _CENTS: Array[int] = [
	5,
	10,
	25,
	50,
	100,
	200,
	500,
	1000,
	2000,
	5000,
	10000,
	20000,
	50000,
	100000,
	200000,
	1000000,
	2000000
]
## One ink per piece (matches tools/art/pieces.mjs): metal-like for the 1992 coins, the tree's colour
## for the tree coins, the bill's colour for the bills.
const _INKS: Array[Color] = [
	Color("#a35f2c"),
	Color("#8a7424"),
	Color("#5f6a70"),
	Color("#7a5a1e"),
	Color("#4a5aa0"),
	Color("#a8477a"),
	Color("#a0522d"),
	Color("#5a6b2e"),
	Color("#9c3b2e"),
	Color("#4f5a66"),
	Color("#6a3f86"),
	Color("#2a6a6e"),
	Color("#3d7a45"),
	Color("#b5532a"),
	Color("#8a4a62"),
	Color("#2f5f8f"),
	Color("#6b4a2a")
]

static var _textures := {}


static func value_cents(tier: int) -> int:
	return _CENTS[tier - 1]


static func is_bill(tier: int) -> bool:
	return tier >= FIRST_BILL


static func id(tier: int) -> String:
	return IDS[tier - 1]


## The value as printed on the piece, the same in both languages: "25¢", "$100".
static func label(tier: int) -> String:
	var cents := value_cents(tier)
	return "%d¢" % cents if cents < 100 else "$%d" % (cents / 100)


static func ink(tier: int) -> Color:
	return _INKS[tier - 1]


static func art_path(tier: int, full: bool) -> String:
	return "res://src/pieces/art/%s-%s.svg" % [id(tier), "full" if full else "simple"]


## The piece's drawing, or null while its art doesn't exist yet. Kept loaded once asked for: a
## texture loaded inside a _draw() and dropped right after is freed before the frame renders.
static func texture(tier: int, full: bool) -> Texture2D:
	var path := art_path(tier, full)
	if not _textures.has(path):
		_textures[path] = load(path) if ResourceLoader.exists(path) else null
	return _textures[path]


static func name_key(tier: int) -> String:
	return "PIECE_%s_NAME" % id(tier).to_upper()


static func motif_key(tier: int) -> String:
	return "PIECE_%s_MOTIF" % id(tier).to_upper()


## What the piece bought when it came out (the album card's text).
static func card_key(tier: int) -> String:
	return "PIECE_%s_CARD" % id(tier).to_upper()

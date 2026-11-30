class_name PieceView
extends Control
## One piece drawn as on the board: its drawing with the value inside (under a coin's motif, at the
## right of a bill). The board, the album, the card and the toast all draw pieces through draw_piece.

const PAPER := Color("#f1e6d6")
## A bill's width over its height.
const BILL_ASPECT := 2.0
## A coin's value, as a share of the coin's width.
const LABEL_SIZE := 0.19
## A bill's value, as a share of the bill's height (made smaller if it would run into the drawing).
const BILL_LABEL_SIZE := 0.26
## Where a bill's drawing ends (tools/art/pieces.mjs clips it at 196 of 300): the value stays right of it.
const BILL_FREE_FROM := 0.66

var tier := 1
var full := true


func _init(t: int = 1, full_detail: bool = true) -> void:
	tier = t
	full = full_detail
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The piece inside this view: a square for a coin, a 2:1 band for a bill, as large as fits, centred.
func piece_rect() -> Rect2:
	var aspect := BILL_ASPECT if Pieces.is_bill(tier) else 1.0
	var w := minf(size.x, size.y * aspect)
	var h := w / aspect
	return Rect2((size - Vector2(w, h)) / 2.0, Vector2(w, h))


func _draw() -> void:
	draw_piece(self, piece_rect(), tier, 1.0, full)


## The value's font size: a share of a coin's width; on a bill, as large as fits right of the drawing.
static func label_size(r: Rect2, t: int) -> int:
	if not Pieces.is_bill(t):
		return int(r.size.x * LABEL_SIZE)
	var font := ThemeDB.fallback_font
	var text := Pieces.label(t)
	var room := r.size.x * (1.0 - BILL_FREE_FROM) - r.size.y * 0.14
	var size := int(r.size.y * BILL_LABEL_SIZE)
	while size > 6 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	return size


## Where the value's baseline starts for a label of that width.
static func label_position(r: Rect2, t: int, text_width: float) -> Vector2:
	if Pieces.is_bill(t):
		return Vector2(r.end.x - text_width - r.size.y * 0.14, r.end.y - r.size.y * 0.16)
	return Vector2(r.get_center().x - text_width / 2.0, r.position.y + r.size.y * 0.88)


static func draw_piece(ci: CanvasItem, r: Rect2, t: int, alpha: float, full_detail := true) -> void:
	var ink := Color(Pieces.ink(t), alpha)
	var texture := Pieces.texture(t, full_detail)
	if texture:
		ci.draw_texture_rect(texture, r, false, Color(1, 1, 1, alpha))
	elif Pieces.is_bill(t):
		ci.draw_rect(r, Color(PAPER, alpha))
		ci.draw_rect(r.grow(-r.size.y * 0.04), ink, false, r.size.y * 0.03)
	else:
		var radius := r.size.x / 2.0
		ci.draw_circle(r.get_center(), radius, Color(PAPER, alpha), true, -1, true)
		ci.draw_circle(r.get_center(), radius * 0.94, ink, false, radius * 0.05, true)
	var font := ThemeDB.fallback_font
	var font_size := label_size(r, t)
	var text := Pieces.label(t)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	ci.draw_string(
		font, label_position(r, t, w), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink
	)

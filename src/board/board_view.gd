class_name BoardView
extends Control
## The 4×4 board: draws the pieces, reads swipes, and animates each turn (slide, then a merge pop
## and the new piece fading in). The animation is driven by advance(), so tests can step it.

signal swiped(dir: Vector2i)
signal turn_shown

const PAPER := Color("#f1e6d6")
const CELL := Color("#e3d2ba")
const LINE := Color("#4a3b2e")
const SLIDE_TIME := 0.1
const POP_TIME := 0.12
## How much a merged piece grows at the top of its bounce.
const POP_SCALE := 0.15
## The gap between cells, as a fraction of the board's side.
const GAP := 0.025
## A bill's width over its height.
const BILL_ASPECT := 2.0

var _cells := PackedInt32Array()
## The board before the turn being animated, and the turn; null when idle.
var _before := PackedInt32Array()
var _turn: GameState.Turn = null
var _time := 0.0
var _press_at := Vector2.ZERO
var _pressing := false


func _init() -> void:
	_cells.resize(Board.SIZE * Board.SIZE)
	mouse_filter = Control.MOUSE_FILTER_STOP


func side() -> float:
	return minf(size.x, size.y)


func _origin() -> Vector2:
	return (size - Vector2(side(), side())) / 2.0


func cell_size() -> float:
	var s := side()
	return (s - s * GAP * (Board.SIZE + 1)) / Board.SIZE


func cell_rect(cell: int) -> Rect2:
	var s := side()
	var c := cell_size()
	var gap := s * GAP
	var col := cell % Board.SIZE
	var row := cell / Board.SIZE
	return Rect2(_origin() + Vector2(gap + col * (c + gap), gap + row * (c + gap)), Vector2(c, c))


## Where a piece of this tier sits inside its cell: a square for coins, a wide band for bills.
func piece_rect(cell: int, tier: int) -> Rect2:
	var r := cell_rect(cell).grow(-cell_size() * 0.06)
	if not Pieces.is_bill(tier):
		return r
	var h := r.size.x / BILL_ASPECT
	return Rect2(r.position + Vector2(0, (r.size.y - h) / 2.0), Vector2(r.size.x, h))


func shown_cells() -> PackedInt32Array:
	return _cells


func is_animating() -> bool:
	return _turn != null


func show_cells(cells: PackedInt32Array) -> void:
	_turn = null
	_cells = cells.duplicate()
	queue_redraw()


## Animates a turn from the cells shown now. A turn still animating is finished first.
func play_turn(turn: GameState.Turn) -> void:
	if _turn != null:
		_finish()
	if not turn.move.moved:
		return
	_before = _cells.duplicate()
	_turn = turn
	_cells = turn.move.cells.duplicate()
	if turn.spawned:
		_cells[turn.spawned.cell] = turn.spawned.tier
	_time = 0.0
	queue_redraw()


func advance(dt: float) -> void:
	if _turn == null:
		return
	_time += dt
	if _time >= SLIDE_TIME + POP_TIME - 0.0001:
		_finish()
	queue_redraw()


func _finish() -> void:
	_turn = null
	queue_redraw()
	turn_shown.emit()


func _process(delta: float) -> void:
	advance(delta)


func _gui_input(event: InputEvent) -> void:
	var at := Vector2.ZERO
	var pressed := false
	if event is InputEventScreenTouch:
		at = event.position
		pressed = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		at = event.position
		pressed = event.pressed
	else:
		return
	if pressed:
		_press_at = at
		_pressing = true
		return
	if not _pressing:
		return
	_pressing = false
	var dir := Swipe.direction(at - _press_at)
	if dir != Vector2i.ZERO:
		swiped.emit(dir)
	accept_event()


func _draw() -> void:
	draw_rect(Rect2(_origin(), Vector2(side(), side())), CELL.darkened(0.08))
	for c in _cells.size():
		draw_rect(cell_rect(c), CELL)
	if _turn == null:
		for c in _cells.size():
			if _cells[c]:
				_draw_piece(piece_rect(c, _cells[c]), _cells[c], 1.0)
	elif _time < SLIDE_TIME:
		_draw_slide(_time / SLIDE_TIME)
	else:
		_draw_pop((_time - SLIDE_TIME) / POP_TIME)


## Pieces travelling along their steps; still pieces where they were.
func _draw_slide(f: float) -> void:
	var e := ease(f, 0.5)
	var moving := {}
	for step: Dictionary in _turn.move.steps:
		moving[step.from] = step.to
	for c in _before.size():
		var tier := _before[c]
		if not tier:
			continue
		var from := piece_rect(c, tier)
		if moving.has(c):
			var to := piece_rect(moving[c], tier)
			from.position = from.position.lerp(to.position, e)
		_draw_piece(from, tier, 1.0)


## The board after the slide: merged pieces bounce, the new piece fades in.
func _draw_pop(f: float) -> void:
	var merged := {}
	for m: Dictionary in _turn.move.merges:
		merged[m.cell] = true
	var spawn_cell: int = _turn.spawned.get("cell", -1)
	for c in _cells.size():
		var tier := _cells[c]
		if not tier:
			continue
		var r := piece_rect(c, tier)
		var alpha := 1.0
		if merged.has(c):
			r = r.grow(r.size.x * POP_SCALE * sin(PI * f) / 2.0)
		elif c == spawn_cell:
			alpha = f
			r = r.grow(-r.size.x * 0.3 * (1.0 - f) / 2.0)
		_draw_piece(r, tier, alpha)


func _draw_piece(r: Rect2, tier: int, alpha: float) -> void:
	var ink := Color(Pieces.ink(tier), alpha)
	var paper := Color(PAPER, alpha)
	var texture := Pieces.texture(tier, true)
	if texture:
		draw_texture_rect(texture, r, false, Color(1, 1, 1, alpha))
	elif Pieces.is_bill(tier):
		draw_rect(r, paper)
		draw_rect(r.grow(-r.size.y * 0.04), ink, false, r.size.y * 0.03)
	else:
		var radius := r.size.x / 2.0
		draw_circle(r.get_center(), radius, paper, true, -1, true)
		draw_circle(r.get_center(), radius * 0.94, ink, false, radius * 0.05, true)
	_draw_label(r, tier, ink)


## The value, small: under a coin's centre, at the right of a bill.
func _draw_label(r: Rect2, tier: int, ink: Color) -> void:
	var font := get_theme_default_font()
	var font_size := int(cell_size() * 0.17)
	var text := Pieces.label(tier)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at: Vector2
	if Pieces.is_bill(tier):
		at = Vector2(r.end.x - w - r.size.y * 0.14, r.end.y - r.size.y * 0.16)
	else:
		at = Vector2(r.get_center().x - w / 2.0, r.position.y + r.size.y * 0.88)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)

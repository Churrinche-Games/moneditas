class_name AlbumView
extends Control
## The album: one slot per piece, in order. A piece not made yet shows its outline and "?"; a found
## one shows its drawing and value, and asks for its card when tapped. Also builds a piece's card,
## used by the toast and the win.

signal card_requested(tier: int)
signal closed

const PAPER := Color("#f1e6d6")
const LINE := Color("#4a3b2e")
const PAD := 32.0
const GAP := 12
const MAX_COLUMN := 720.0
const COLUMNS := 4
const TITLE_H := 72.0
const BUTTON_H := 96.0

## Where the album lays out, in its own coordinates (the device safe area); empty = all of it.
var area_rect := Rect2():
	set(value):
		area_rect = value
		_layout()

var _title: Label
var _scroll: ScrollContainer
var _grid: GridContainer
var _close: Button
var _slots: Array[Button] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 44)
	add_child(_title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", GAP)
	_grid.add_theme_constant_override("v_separation", GAP)
	_scroll.add_child(_grid)
	for tier in range(1, Pieces.COUNT + 1):
		var s := AlbumSlot.new(tier)
		s.pressed.connect(_on_slot.bind(tier))
		_grid.add_child(s)
		_slots.append(s)
	_close = Button.new()
	_close.focus_mode = Control.FOCUS_NONE
	_close.pressed.connect(close)
	add_child(_close)


func _ready() -> void:
	_close.text = tr("KIT_CLOSE")
	_layout()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


func slot(tier: int) -> Button:
	return _slots[tier - 1]


func close_button() -> Button:
	return _close


## Whether the slots don't all fit and the grid scrolls.
func scrolls() -> bool:
	return _grid.get_combined_minimum_size().y > _scroll.size.y + 0.5


func show_progress(found: Array[int]) -> void:
	_title.text = tr("ALBUM_PROGRESS") % [found.size(), Pieces.COUNT]
	for s in _slots:
		(s as AlbumSlot).set_found((s as AlbumSlot).tier in found)


func close() -> void:
	if is_inside_tree():
		get_parent().remove_child(self)
	closed.emit()
	queue_free()


func _on_slot(tier: int) -> void:
	if (slot(tier) as AlbumSlot).found:
		card_requested.emit(tier)


func _layout() -> void:
	if _grid == null:
		return
	var area := area_rect if area_rect.has_area() else Rect2(Vector2.ZERO, size)
	var column := minf(area.size.x, MAX_COLUMN)
	var inner := column - PAD * 2
	var left := area.position.x + (area.size.x - column) / 2.0 + PAD
	var top := area.position.y + GAP
	_title.position = Vector2(left, top)
	_title.size = Vector2(inner, TITLE_H)
	var cell := (inner - GAP * (COLUMNS - 1)) / COLUMNS
	for s in _slots:
		s.custom_minimum_size = Vector2(cell, cell)
	_scroll.position = Vector2(left, top + TITLE_H + GAP)
	_scroll.size = Vector2(inner, area.end.y - BUTTON_H - GAP * 2 - _scroll.position.y)
	_close.position = Vector2(left, area.end.y - BUTTON_H - GAP)
	_close.size = Vector2(inner, BUTTON_H)


## Fills a sheet with a piece's card: its drawing, name, motif and what it bought.
static func open_card(sheet: KitSheet, tier: int) -> void:
	var holder := sheet.add_image(null, 220)
	var piece := PieceView.new(tier)
	piece.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(piece)
	var title := sheet.add_title(TranslationServer.translate(Pieces.name_key(tier)))
	title.add_theme_color_override("font_color", Pieces.ink(tier))
	sheet.add_text(TranslationServer.translate(Pieces.motif_key(tier)))
	sheet.add_text(TranslationServer.translate(Pieces.card_key(tier)))


## One album slot: the piece and its value when found, else its outline and "?".
class AlbumSlot:
	extends Button
	var tier := 0
	var found := false

	func _init(t: int) -> void:
		tier = t
		flat = true
		focus_mode = Control.FOCUS_NONE

	func set_found(value: bool) -> void:
		found = value
		text = "" if found else "?"
		for child in get_children():
			if child is PieceView:
				child.free()
		if found:
			var piece := PieceView.new(tier)
			piece.set_anchors_preset(Control.PRESET_FULL_RECT)
			piece.offset_left = 8
			piece.offset_top = 8
			piece.offset_right = -8
			piece.offset_bottom = -8
			add_child(piece)
		var ink := Pieces.ink(tier) if found else Color(LINE, 0.5)
		add_theme_color_override("font_color", ink)
		add_theme_color_override("font_hover_color", ink)
		add_theme_color_override("font_pressed_color", ink)
		queue_redraw()

	## A piece not found yet: its outline.
	func _draw() -> void:
		if found:
			return
		var r := Rect2(Vector2.ZERO, size).grow(-size.x * 0.12)
		var ink := Color(Pieces.ink(tier), 1.0 if found else 0.35)
		if Pieces.is_bill(tier):
			var h := r.size.x / 2.0
			var band := Rect2(r.position + Vector2(0, (r.size.y - h) / 2.0), Vector2(r.size.x, h))
			draw_rect(band, ink, false, 3.0)
		else:
			draw_circle(r.get_center(), r.size.x / 2.0, ink, false, 3.0, true)

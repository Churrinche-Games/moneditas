class_name DiscoveryToast
extends PanelContainer
## A small card that slides up when a piece is made for the first time. It stays a few seconds and
## never stops play; tapping it opens the piece's card. Several discoveries queue up.

signal pressed(tier: int)

const SHOW_TIME := 3.0

var _queue: Array[int] = []
var _time := 0.0
## A tap counts once: Android sends both a touch and an emulated mouse click for it.
var _pressing := false
var _image: PieceView
var _title: Label
var _name: Label


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	_image = PieceView.new(1, false)
	_image.custom_minimum_size = Vector2(128, 80)
	row.add_child(_image)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(texts)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 24)
	texts.add_child(_title)
	_name = Label.new()
	texts.add_child(_name)


## The pieces waiting to be shown, the one on screen first.
func queued() -> Array[int]:
	return _queue.duplicate()


func show_piece(tier: int) -> void:
	_queue.append(tier)
	if _queue.size() == 1:
		_show_current()


func clear() -> void:
	_queue.clear()
	visible = false


func advance(dt: float) -> void:
	if _queue.is_empty():
		return
	_time += dt
	if _time >= SHOW_TIME:
		_next()


func _process(delta: float) -> void:
	advance(delta)


func _gui_input(event: InputEvent) -> void:
	var is_tap: bool = (
		event is InputEventScreenTouch
		or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
	)
	if not is_tap:
		return
	if event.pressed:
		_pressing = true
		return
	if not _pressing or _queue.is_empty():
		return
	_pressing = false
	var tier := _queue[0]
	_next()
	pressed.emit(tier)
	accept_event()


func _next() -> void:
	_queue.pop_front()
	if _queue.is_empty():
		visible = false
	else:
		_show_current()


func _show_current() -> void:
	_time = 0.0
	var tier := _queue[0]
	_image.tier = tier
	_image.queue_redraw()
	_title.text = tr("NEW_PIECE")
	_name.text = tr(Pieces.name_key(tier))
	_name.add_theme_color_override("font_color", Pieces.ink(tier))
	visible = true

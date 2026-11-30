class_name DiscoveryToast
extends PanelContainer
## A small card that slides up when a piece is made for the first time. It stays a few seconds and
## never stops play; tapping it opens the piece's card. Several discoveries queue up.

signal pressed(tier: int)

const SHOW_TIME := 3.0

var _queue: Array[int] = []
var _time := 0.0
var _image: TextureRect
var _title: Label
var _name: Label


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	_image = TextureRect.new()
	_image.custom_minimum_size = Vector2(96, 72)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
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
	var released: bool = (
		(event is InputEventMouseButton and not event.pressed)
		or (event is InputEventScreenTouch and not event.pressed)
	)
	if released and not _queue.is_empty():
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
	_image.texture = Pieces.texture(tier, false)
	_title.text = tr("NEW_PIECE")
	_name.text = tr(Pieces.name_key(tier))
	_name.add_theme_color_override("font_color", Pieces.ink(tier))
	visible = true

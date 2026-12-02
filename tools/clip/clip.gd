extends Node
## Plays the gameplay clip (clip_plan.gd) on the real game screen, for Godot's Movie Maker:
##   godot --path . --write-movie out.avi --fixed-fps 30 --resolution 1080x1920 \
##     res://tools/clip/clip.tscn -- <es|en>
## Time is counted in frames' deltas, which Movie Maker fixes, so every run is the same.
## Lives in tools/, which the export presets leave out.

const Plan := preload("res://tools/clip/clip_plan.gd")
const DIR := "user://clip"
## Where the caption card sits: the top margin, or the album's empty middle (canvas pixels).
const TOP_Y := 24.0
const LOW_Y := 960.0

var _lang := "es"
var _time := 0.0
var _next_swipe := 0
var _win_closed := false
var _album_opened := false
var _screen: GameScreen
var _caption: Label


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_lang = args[0]
	var path := _fresh_store()
	_screen = load("res://src/screen/game_screen.tscn").instantiate()
	_screen.store_path = path
	add_child(_screen)
	# Sound picks free players by the clock; the clip's clock is its own time.
	_screen.sound.clock = func() -> float: return _time
	_build_caption()


func _process(delta: float) -> void:
	# A hidden or covered window isn't drawn, and Movie Maker then repeats the last image while
	# the sound goes on: a frozen clip. Fail instead (clip.sh keeps the window on top).
	if not DisplayServer.window_can_draw():
		push_error("clip: the window stopped drawing at %.2f s; the recording is frozen" % _time)
		get_tree().quit(1)
		return
	while _next_swipe < Plan.SWIPES.size() and _time >= float(Plan.SWIPES[_next_swipe].at):
		_screen.swipe(Plan.SWIPES[_next_swipe].dir)
		_next_swipe += 1
	if not _win_closed and _time >= Plan.CLOSE_WIN_AT:
		_win_closed = true
		for sheet in _screen.find_children("", "KitSheet", false, false):
			(sheet as KitSheet).close()
	if not _album_opened and _time >= Plan.OPEN_ALBUM_AT:
		_album_opened = true
		_screen.album_button().pressed.emit()
	var caption := Plan.caption_at(_time)
	var card := _caption.get_parent() as Control
	card.visible = not caption.is_empty()
	if card.visible:
		_caption.text = caption[_lang]
		card.position.y = LOW_Y if caption.get("low", false) else TOP_Y
	if _time >= Plan.LENGTH:
		get_tree().quit()
	_time += delta


## A save with the plan's board, album and language, so the screen opens on the clip's start.
func _fresh_store() -> String:
	DirAccess.make_dir_recursive_absolute(DIR)
	var path := DIR.path_join("%s.json" % _lang)
	for suffix in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(path + suffix)
	var store := GameStore.new(path)
	store.set_setting("language", _lang)
	store.save_game(Plan.start_state())
	var p := Progress.new()
	p.found = Plan.FOUND.duplicate()
	p.best_cents = Plan.BEST_CENTS
	store.save_progress(p)
	return path


## A dark card centred across the screen; _process sets its text and height.
func _build_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var card := PanelContainer.new()
	card.theme = KitTheme.make(GameScreen.PALETTE)
	var style := StyleBoxFlat.new()
	style.bg_color = GameScreen.LINE
	style.set_corner_radius_all(16)
	style.content_margin_left = 32
	style.content_margin_right = 32
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", style)
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	layer.add_child(card)
	_caption = Label.new()
	_caption.add_theme_font_size_override("font_size", 44)
	_caption.add_theme_color_override("font_color", GameScreen.PAPER)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(_caption)

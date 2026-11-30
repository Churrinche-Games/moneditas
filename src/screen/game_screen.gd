class_name GameScreen
extends Control
## The Moneditas screen: header, score and best, the album button, the board and "New game".
## Every turn goes through GameState, is recorded in Progress and saved before it is animated.

const PAPER := Color("#f1e6d6")
const LINE := Color("#4a3b2e")
const PALETTE := {
	"paper": PAPER, "line": LINE, "accent": Color("#b5532a"), "error": Color("#c0392b")
}
## Side padding of the column (16 dp).
const PAD := 32.0
const GAP := 12
const MAX_COLUMN := 720.0
const HEADER_H := 72.0
const META_H := 56.0
const ALBUM_H := 72.0
## Buttons are at least 48 dp tall.
const BUTTON_H := 96.0
## Everything in the column except the board, including gaps and the top and bottom margins.
const CHROME := HEADER_H + META_H + ALBUM_H + BUTTON_H + GAP * 4 + 48.0
const SOUND_ON := preload("res://src/brand/sound-on.svg")
const SOUND_OFF := preload("res://src/brand/sound-off.svg")
const SLUG := "moneditas"

var store_path := "user://moneditas.json"
## Where the About, Feedback and Support pages read the game's facts (tests point elsewhere).
var info_path := KitGameInfo.PATH
## The build's store (KitGameInfo.store()) unless a test sets it.
var store_override := &""
## The screen lays out inside the device's safe area; tests set this to pretend a notch.
var safe_rect_override := Rect2()
## What leaving does after the back button and "Leave" (tests replace it).
var quit_handler: Callable
var state: GameState
var board: BoardView
var toast: DiscoveryToast
var sound: KitSound

var _store: GameStore
var _progress: Progress
var _settings: Dictionary
var _language := ""
var _sheet: KitSheet
var _fireworks: KitFireworks
var _album: AlbumView

var _ui: Control
var _column: VBoxContainer
var _header: HBoxContainer
var _meta: HBoxContainer
var _score_label: Label
var _best_label: Label
var _album_button: Button
var _new_game_button: Button
var _sound_button: Button
var _settings_button: Button


func _ready() -> void:
	theme = KitTheme.make(PALETTE)
	if not quit_handler.is_valid():
		quit_handler = get_tree().quit
	_store = GameStore.new(store_path)
	_settings = _store.settings()
	_language = KitLanguage.apply(_settings.language)
	_progress = _store.load_progress()
	sound = KitSound.new()
	add_child(sound)
	for effect in effects():
		sound.add_effect(effect, load("res://src/sound/%s.wav" % effect))
	sound.set_music(load("res://src/sound/music.wav"))
	_build()
	_apply_sound()
	var saved := _store.load_game()
	if saved != null:
		_set_state(saved)
		_record_discoveries()
	else:
		_start()
	_layout()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			if _column != null:
				_layout()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST:
			_save()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_on_back()


## Every sound effect: a slide, merge_<tier> for making each tier (2..17), and the moments.
static func effects() -> Array[StringName]:
	var out: Array[StringName] = [&"slide", &"discover", &"over", &"win", &"pop"]
	for tier in range(2, Pieces.COUNT + 1):
		out.append(StringName("merge_%d" % tier))
	return out


func sound_button() -> Button:
	return _sound_button


func settings_button() -> Button:
	return _settings_button


func album_button() -> Button:
	return _album_button


func new_game_button() -> Button:
	return _new_game_button


## The album while it's open, else null.
func album() -> AlbumView:
	return _album if is_instance_valid(_album) and not _album.is_queued_for_deletion() else null


## The win's show while it runs, else null.
func fireworks() -> KitFireworks:
	return _fireworks if is_instance_valid(_fireworks) else null


func layout_parts() -> Dictionary:
	return {
		"header": _header,
		"meta": _meta,
		"album": _album_button,
		"board": board,
		"new_game": _new_game_button,
	}


## One swipe (or key): the turn is applied, recorded and saved, then shown.
func swipe(dir: Vector2i) -> void:
	if state == null or state.over or _sheet != null or album() != null:
		return
	var turn := state.move(dir)
	if not turn.move.moved:
		return
	var found := _progress.record(state)
	var won := _progress.take_win()
	var new_best := _progress.record_score(state.score_cents)
	_save()
	board.play_turn(turn)
	_refresh()
	_play_turn_sound(turn)
	var shown := false
	for tier in found:
		if not (won and tier == Pieces.WIN_TIER):
			toast.show_piece(tier)
			shown = true
	if shown:
		sound.play(&"discover")
	if won:
		_show_win()
	elif state.over:
		_show_over(new_best)


## The highest merge's sound, or a plain slide.
func _play_turn_sound(turn: GameState.Turn) -> void:
	var top := 0
	for m: Dictionary in turn.move.merges:
		top = maxi(top, m.tier)
	sound.play(StringName("merge_%d" % top) if top else &"slide")


func _unhandled_input(event: InputEvent) -> void:
	if _sheet != null or album() != null or not event is InputEventKey or not event.pressed:
		return
	var dir := Swipe.key_direction((event as InputEventKey).keycode)
	if dir == Vector2i.ZERO:
		return
	swipe(dir)
	if is_inside_tree():
		get_viewport().set_input_as_handled()


# --- games --------------------------------------------------------------------------------------


func request_new_game() -> void:
	if not GameStore.needs_confirm_to_discard(state):
		_start()
		return
	var sheet := _open_sheet()
	sheet.add_title(tr("CONFIRM_NEW_TITLE"))
	sheet.add_text(tr("CONFIRM_NEW_TEXT"))
	sheet.add_button(tr("CONFIRM_NEW_YES"), _start)
	sheet.add_button(tr("KIT_CANCEL"))


func _start() -> void:
	_end_fireworks()
	toast.clear()
	_set_state(GameState.new_game(randi()))
	_record_discoveries()
	_save()


## Pieces on the board that aren't in the album yet (a new game's first 5¢, an old save's pieces).
func _record_discoveries() -> void:
	for tier in _progress.record(state):
		toast.show_piece(tier)
	_save_progress()
	_refresh()


func _set_state(next: GameState) -> void:
	state = next
	board.show_cells(state.cells)
	_refresh()


func _save() -> void:
	if state != null:
		_store.save_game(state)
	_save_progress()


func _save_progress() -> void:
	_store.save_progress(_progress)


# --- building -----------------------------------------------------------------------------------


func _build() -> void:
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	move_child(_ui, 0)
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(bg)
	_column = VBoxContainer.new()
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_theme_constant_override("separation", GAP)
	_column.sort_children.connect(_place_toast)
	_ui.add_child(_column)

	_header = _row(HEADER_H)
	var title := Label.new()
	title.text = tr("TITLE")
	title.add_theme_font_size_override("font_size", 44)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header.add_child(title)
	_sound_button = _button("", _toggle_mute, 72)
	_sound_button.expand_icon = true
	_sound_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header.add_child(_sound_button)
	_settings_button = _button(tr("SETTINGS_TITLE"), _show_settings)
	_header.add_child(_settings_button)

	_meta = _row(META_H)
	_score_label = Label.new()
	_score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meta.add_child(_score_label)
	_best_label = Label.new()
	_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_meta.add_child(_best_label)

	_album_button = _button("", _show_album)
	_album_button.custom_minimum_size = Vector2(0, ALBUM_H)
	_column.add_child(_album_button)

	board = BoardView.new()
	board.swiped.connect(swipe)
	_column.add_child(board)

	_new_game_button = _button(tr("NEW_GAME"), request_new_game)
	_new_game_button.custom_minimum_size = Vector2(0, BUTTON_H)
	_column.add_child(_new_game_button)

	if toast == null:
		toast = DiscoveryToast.new()
		toast.pressed.connect(_show_card)
		add_child(toast)


## Builds the controls again (after a language change); the game itself is untouched.
func _rebuild() -> void:
	_ui.free()
	_build()
	board.show_cells(state.cells)
	_refresh()
	_apply_sound()
	_layout()


func _row(height: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, height)
	row.add_theme_constant_override("separation", GAP)
	_column.add_child(row)
	return row


func _button(text: String, on_press: Callable, min_width: float = 0.0) -> Button:
	var b := Button.new()
	b.text = text
	# Buttons never take keyboard focus: the arrows belong to the board.
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(min_width, 0)
	b.pressed.connect(on_press)
	return b


## The device safe area in the screen's coordinates (or the test's override).
func _safe_area() -> Rect2:
	var area := Rect2(Vector2.ZERO, size)
	if safe_rect_override.has_area():
		return safe_rect_override
	if is_inside_tree():
		return KitMobile.current_safe_rect(get_viewport()).intersection(area)
	return area


## A centred column at most 720 wide, the square board as large as fits beside the rest.
func _layout() -> void:
	var area := _safe_area()
	if _sheet != null:
		_sheet.area_rect = area
	if album() != null:
		_album.area_rect = area
	var view := area.size
	var column := minf(view.x, MAX_COLUMN)
	var inner := column - PAD * 2
	var side := maxf(0.0, minf(inner, view.y - CHROME))
	var left := area.position.x + (view.x - column) / 2.0 + PAD
	_column.position = Vector2(left, area.position.y)
	_column.size = Vector2(inner, view.y)
	board.custom_minimum_size = Vector2(side, side)
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


## The toast covers the "New game" row while it shows.
func _place_toast() -> void:
	toast.position = _new_game_button.get_global_rect().position - get_global_rect().position
	toast.size = _new_game_button.size


# --- refreshing ---------------------------------------------------------------------------------


func _refresh() -> void:
	if state == null:
		return
	_score_label.text = "%s  %s" % [tr("SCORE"), Money.format(state.score_cents, _language)]
	_best_label.text = "%s  %s" % [tr("BEST"), Money.format(_progress.best_cents, _language)]
	_album_button.text = tr("ALBUM_PROGRESS") % [_progress.found.size(), Pieces.COUNT]


# --- sheets -------------------------------------------------------------------------------------


func _open_sheet() -> KitSheet:
	if _sheet != null:
		_sheet.close()
	_sheet = KitSheet.new()
	_sheet.area_rect = _safe_area()
	var opened := _sheet
	_sheet.closed.connect(
		func() -> void:
			if _sheet == opened:
				_sheet = null
	)
	add_child(_sheet)
	return _sheet


## Android back: closes the open sheet, else the album, else asks before leaving.
func _on_back() -> void:
	if _sheet != null:
		_sheet.close()
		return
	if album() != null:
		_album.close()
		return
	var sheet := _open_sheet()
	sheet.add_title(tr("KIT_LEAVE_TITLE") % tr("TITLE"))
	sheet.add_text(tr("KIT_LEAVE_TEXT"))
	sheet.add_button(tr("KIT_LEAVE_YES"), _leave)
	sheet.add_button(tr("KIT_CANCEL"))


func _leave() -> void:
	_save()
	quit_handler.call()


func _show_card(tier: int) -> void:
	var sheet := _open_sheet()
	AlbumView.open_card(sheet, tier)
	sheet.add_button(tr("KIT_CLOSE"))


func _show_album() -> void:
	_album = AlbumView.new()
	_album.area_rect = _safe_area()
	_album.card_requested.connect(_show_card)
	add_child(_album)
	_album.show_progress(_progress.found)


## The $100 bill, the first time ever: fireworks over its card.
func _show_win() -> void:
	sound.play(&"win")
	var sheet := _open_sheet()
	sheet.add_title(tr("WIN_TITLE"))
	AlbumView.open_card(sheet, Pieces.WIN_TIER)
	sheet.add_text(tr("WIN_TEXT"))
	sheet.add_button(tr("KEEP_PLAYING"))
	if state.over:
		sheet.closed.connect(_show_over.bind(false))
	_launch_fireworks()


func _show_over(new_best: bool) -> void:
	sound.play(&"over")
	var sheet := _open_sheet()
	sheet.add_title(tr("OVER_TITLE"))
	sheet.add_text(tr("OVER_SCORE") % Money.format(state.score_cents, _language))
	if new_best:
		sheet.add_text(tr("OVER_NEW_BEST"))
	else:
		sheet.add_text(tr("OVER_BEST") % Money.format(_progress.best_cents, _language))
	sheet.add_button(tr("PLAY_AGAIN"), _start)
	sheet.add_button(tr("KIT_CLOSE"))


func _show_settings() -> void:
	var sheet := _open_sheet()
	sheet.add_title(tr("SETTINGS_TITLE"))
	sheet.add_check(tr("KIT_MUSIC"), _settings.music, _change_setting.bind("music"))
	sheet.add_check(tr("KIT_EFFECTS"), _settings.effects, _change_setting.bind("effects"))
	sheet.add_text(tr("KIT_LANGUAGE"))
	var languages: Array[Dictionary] = []
	for code: String in KitLanguage.SUPPORTED:
		languages.append({"text": KitLanguage.display_name(code), "value": code})
	sheet.add_choice(languages, _language, _change_language)
	var info := KitGameInfo.from_file(info_path)
	var store := store_override if store_override else KitGameInfo.store()
	sheet.add_button(tr("KIT_ABOUT"), _show_about.bind(info))
	if KitPages.has_more_games(SLUG, store):
		sheet.add_button(
			tr("KIT_MORE_GAMES"), _show_page.bind(KitPages.more_games.bind(SLUG, store))
		)
	if KitPages.has_feedback(info):
		sheet.add_button(tr("KIT_FEEDBACK"), _show_page.bind(KitPages.feedback.bind(info)))
	if KitPages.has_support(info, store):
		sheet.add_button(tr("KIT_SUPPORT"), _show_page.bind(KitPages.support.bind(info, store)))
	sheet.add_button(tr("KIT_CLOSE"))


func _show_about(info: KitGameInfo) -> void:
	KitPages.about(_open_sheet(), info, _show_page.bind(KitPages.licenses))


## Opens a sheet and lets fill(sheet) put a kit page in it.
func _show_page(fill: Callable) -> void:
	fill.call(_open_sheet())


func _change_language(code: String) -> void:
	if code == _language:
		return
	_store.set_setting("language", code)
	_settings = _store.settings()
	_language = KitLanguage.apply(code)
	_rebuild()
	_show_settings()


func _change_setting(value: bool, key: String) -> void:
	_store.set_setting(key, value)
	_settings = _store.settings()
	_apply_sound()


func _apply_sound() -> void:
	sound.music_on = _settings.music and not _settings.muted
	sound.effects_on = _settings.effects and not _settings.muted
	if _sound_button != null:
		_sound_button.icon = SOUND_OFF if _settings.muted else SOUND_ON
		_sound_button.tooltip_text = tr("SOUND_UNMUTE" if _settings.muted else "SOUND_MUTE")


func _toggle_mute() -> void:
	_store.set_setting("muted", not _settings.muted)
	_settings = _store.settings()
	_apply_sound()


## Fireworks over everything, the win sheet included, in the bills' inks; each burst pops.
func _launch_fireworks() -> void:
	_end_fireworks()
	var inks: Array[Color] = []
	for tier in range(Pieces.FIRST_BILL, Pieces.COUNT + 1):
		inks.append(Pieces.ink(tier))
	var show := KitFireworks.new(inks, state.seed)
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	show.burst.connect(func(_i: int) -> void: sound.play(&"pop"))
	add_child(show)
	_fireworks = show


func _end_fireworks() -> void:
	if is_instance_valid(_fireworks):
		_fireworks.queue_free()
	_fireworks = null

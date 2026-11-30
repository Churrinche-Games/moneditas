extends GutTest
## Shared setup and helpers for the screen tests (not a test file itself).

const DIR := "user://test_screen"
const PATH := DIR + "/store.json"
const SIZES := [
	Vector2i(720, 1280), Vector2i(1080, 2400), Vector2i(960, 1280), Vector2i(2276, 1280)
]


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(PATH + f)
	TranslationServer.set_locale("en")


func after_each() -> void:
	TranslationServer.set_locale("en")


## Saves a game with these cells (and, optionally, progress) for the next screen to load.
func _save_board(cells: Array, found: Array[int] = [], won_ever := false) -> GameState:
	var s := GameState.new_game(11)
	s.cells = PackedInt32Array(cells)
	var store := GameStore.new(PATH)
	store.save_game(s)
	var p := Progress.new()
	p.found = found
	p.won_ever = won_ever
	store.save_progress(p)
	store.set_setting("language", "en")
	return s


func _screen(parent: Node = null) -> GameScreen:
	var screen: GameScreen = load("res://src/screen/game_screen.tscn").instantiate()
	screen.store_path = PATH
	screen.store_override = &"play"
	if parent == null:
		add_child_autofree(screen)
	else:
		parent.add_child(screen)
	return screen


func _open_sheet_of(screen: GameScreen) -> KitSheet:
	for child in screen.get_children():
		if child is KitSheet and not child.is_queued_for_deletion():
			return child
	return null


func _button_in(node: Node, text: String) -> Button:
	for child in node.find_children("*", "Button", true, false):
		if (child as Button).text == text:
			return child
	return null


func _texts(node: Node) -> Array[String]:
	var out: Array[String] = []
	for child in node.find_children("*", "", true, false):
		if child is Label or child is Button:
			out.append(child.text)
	return out


func _row(cells: Array) -> Array:
	var out := cells.duplicate()
	out.resize(16)
	for i in range(cells.size(), 16):
		out[i] = 0
	return out

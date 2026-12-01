extends SceneTree
## Store screenshots: the game screen in four scenes, at the store's sizes, in one language.
##   godot --path . -s tools/shots/screenshots.gd -- <out_dir> <es|en> [WxH ...]
## Writes <out_dir>/<W>x<H>-<scene>.png. Each shot is rendered in a SubViewport at the device's
## pixel size with the canvas the project's stretch settings give it (canvas_items, expand from
## 720×1280), so the sizes don't depend on this machine's screen. Needs a window (no --headless).

const BASE := Vector2(720, 1280)
const SCENES: Array[StringName] = [&"board", &"new-piece", &"album", &"win"]
## Phone 9:16 (also Play's tablet slots), a tall phone at Play's 2:1 limit, a 4:3 tablet in portrait
## (the game is portrait-locked), and a 16:9 desktop window (Play's desktop slot needs each side
## at least 1080 px).
const SIZES: Array[Vector2i] = [
	Vector2i(1080, 1920), Vector2i(1080, 2160), Vector2i(1536, 2048), Vector2i(1920, 1080)
]
const DIR := "user://shots"
## A game well under way: coins and the first bills.
const BOARD := [1, 0, 2, 5, 0, 3, 6, 9, 1, 4, 7, 10, 2, 1, 3, 8]
## One swipe left makes the 25¢ coin for the first time; the other rows don't move.
const NEW_PIECE := [2, 2, 0, 1, 4, 1, 5, 6, 7, 6, 8, 9, 1, 10, 4, 5]
## One swipe left makes the $100 bill.
const WIN := [10, 10, 0, 4, 3, 9, 8, 1, 2, 6, 5, 2, 1, 1, 3, 7]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "build/store/screenshots/es"
	if not out.is_absolute_path():
		out = ProjectSettings.globalize_path("res://").path_join(out)
	var lang := args[1] if args.size() > 1 else "es"
	var sizes: Array[Vector2i] = []
	for a in args.slice(2):
		var wh := a.split("x")
		sizes.append(Vector2i(int(wh[0]), int(wh[1])))
	if sizes.is_empty():
		sizes = SIZES
	DirAccess.make_dir_recursive_absolute(out)
	DirAccess.make_dir_recursive_absolute(DIR)
	_run.call_deferred(out, lang, sizes)


## The canvas size Godot gives a window of this size (stretch aspect "expand" from BASE).
static func canvas_for(pixels: Vector2i) -> Vector2i:
	var scale := minf(pixels.x / BASE.x, pixels.y / BASE.y)
	return Vector2i((Vector2(pixels) / scale).round())


func _run(out: String, lang: String, sizes: Array[Vector2i]) -> void:
	for px in sizes:
		for scene in SCENES:
			var image := await _shot(px, lang, scene)
			image.convert(Image.FORMAT_RGB8)
			image.save_png(out.path_join("%dx%d-%s.png" % [px.x, px.y, scene]))
	print("wrote %d screenshots to %s" % [sizes.size() * SCENES.size(), out])
	quit()


func _shot(px: Vector2i, lang: String, scene: StringName) -> Image:
	var path := DIR.path_join("%s.json" % scene)
	for f in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(path + f)
	var store := GameStore.new(path)
	store.set_setting("language", lang)
	var s := GameState.new_game(2026)
	var cells: Array = {&"board": BOARD, &"new-piece": NEW_PIECE, &"win": WIN}.get(scene, BOARD)
	s.cells = PackedInt32Array(cells)
	s.score_cents = 41235
	store.save_game(s)
	var p := Progress.new()
	var found: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	if scene == &"new-piece":
		found = [1, 2, 4, 5, 6, 7, 8, 9, 10]
	elif scene == &"album":
		found = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]
		p.won_ever = true
	p.found = found
	p.best_cents = 98760
	store.save_progress(p)

	var view := SubViewport.new()
	view.size = px
	view.size_2d_override = canvas_for(px)
	view.size_2d_override_stretch = true
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var screen: GameScreen = load("res://src/screen/game_screen.tscn").instantiate()
	screen.store_path = path
	view.add_child(screen)
	await process_frame
	match scene:
		&"new-piece", &"win":
			screen.swipe(Vector2i.LEFT)
			screen.board.advance(1.0)
		&"album":
			screen.album_button().pressed.emit()
	if scene == &"win" and screen.fireworks():
		# After the show, so the $100 card is clean.
		screen.fireworks().advance(KitFireworks.length() + 0.1)
	for i in 6:
		await process_frame
	var image := view.get_texture().get_image()
	view.queue_free()
	await process_frame
	return image

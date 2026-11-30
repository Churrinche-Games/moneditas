extends SceneTree
## Rasterizes the Play store graphics from src/brand into a folder (default build/store):
##   icon-512.png                     the Play icon (opaque)
##   feature-es-419.png, feature-en-US.png   the feature graphic, 1024×500, opaque, with the name
##   cover-630x500.png                the itch.io cover: the name over the feature graphic's board
##   adaptive-preview.png             the adaptive icon's layers composed, for a look (not uploaded)
## Needs a window (the name is drawn with the game's font), so no --headless:
##   godot --path . -s tools/art/render_store.gd -- [out_dir]

const PAPER := Color("#f1e6d6")
const LINE := Color("#4a3b2e")
const TAGLINES := {"es-419": "De moneditas a billetes", "en-US": "From small change to big bills"}

var _out := "build/store"
var _frames := 0
var _views: Dictionary = {}
var _cover: SubViewport
var _failed := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	if not _out.is_absolute_path():
		_out = ProjectSettings.globalize_path("res://").path_join(_out)
	DirAccess.make_dir_recursive_absolute(_out)
	_opaque(_svg("icon.svg", 1.0)).save_png(_out.path_join("icon-512.png"))
	var preview := _svg("icon-background.svg", 1.0)
	preview.blend_rect(_svg("icon-foreground.svg", 1.0), Rect2i(0, 0, 432, 432), Vector2i.ZERO)
	preview.save_png(_out.path_join("adaptive-preview.png"))
	for lang: String in TAGLINES:
		_views[lang] = _feature(TAGLINES[lang])
	_cover = _cover_view()


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false
	for lang: String in _views:
		var image: Image = _views[lang].get_texture().get_image()
		_opaque(image).save_png(_out.path_join("feature-%s.png" % lang))
	_opaque(_cover.get_texture().get_image()).save_png(_out.path_join("cover-630x500.png"))
	print("wrote the store graphics to ", _out)
	quit(1 if _failed else 0)
	return true


func _svg(file: String, scale: float) -> Image:
	var image := Image.new()
	var text := FileAccess.get_file_as_string("res://src/brand/" + file)
	var err := image.load_svg_from_string(text, scale)
	assert(err == OK, file)
	image.convert(Image.FORMAT_RGBA8)
	return image


func _opaque(image: Image) -> Image:
	image.convert(Image.FORMAT_RGB8)
	return image


## A game in progress for the feature graphic and the cover: tiers in board order, 0 = empty.
const BOARD := [1, 0, 3, 5, 0, 2, 7, 9, 1, 4, 11, 13, 0, 2, 6, 14]
const BOARD_COLOR := Color("#d1c1ab")
const CELL_COLOR := Color("#e3d2ba")


func _cover_view() -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(630, 500)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var paper := ColorRect.new()
	paper.color = PAPER
	paper.size = view.size
	view.add_child(paper)
	view.add_child(_board(Vector2((630 - 360) / 2.0, 122), 360))
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.9
	var title := Label.new()
	title.text = "Moneditas"
	title.add_theme_font_override("font", bold)
	title.add_theme_font_size_override("font_size", 84)
	title.add_theme_color_override("font_color", LINE)
	title.size = Vector2(630, 110)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 8)
	view.add_child(title)
	return view


func _feature(tagline: String) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(1024, 500)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var art := TextureRect.new()
	art.texture = ImageTexture.create_from_image(_svg("feature.svg", 1.0))
	view.add_child(art)
	view.add_child(_board(Vector2(572, 34), 432))
	view.add_child(_merge_hint(Vector2(62, 360)))
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.9
	var title := Label.new()
	title.text = "Moneditas"
	title.add_theme_font_override("font", bold)
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", LINE)
	title.position = Vector2(56, 136)
	view.add_child(title)
	var sub := Label.new()
	sub.text = tagline
	sub.add_theme_font_size_override("font_size", 30)
	sub.add_theme_color_override("font_color", LINE)
	sub.position = Vector2(62, 300)
	view.add_child(sub)
	# The name and the tagline stay clear of the board (it starts at x = 572).
	for label: Label in [title, sub]:
		var right := label.position.x + label.get_minimum_size().x
		if right > 552:
			push_error("feature graphic: '%s' reaches x = %d, into the board" % [label.text, right])
			_failed = true
	return view


## The board with pieces drawn by the game (values inside), side × side at origin.
func _board(origin: Vector2, side: float) -> Control:
	var board := ColorRect.new()
	board.color = BOARD_COLOR
	board.position = origin
	board.size = Vector2(side, side)
	var gap := side * 0.023
	var cell := (side - gap * 5) / 4
	for i in BOARD.size():
		var at := Vector2(gap + (i % 4) * (cell + gap), gap + (i / 4) * (cell + gap))
		var bg := ColorRect.new()
		bg.color = CELL_COLOR
		bg.position = at
		bg.size = Vector2(cell, cell)
		board.add_child(bg)
		if BOARD[i]:
			var piece := PieceView.new(BOARD[i])
			piece.position = at + Vector2(cell, cell) * 0.06
			piece.size = Vector2(cell, cell) * 0.88
			board.add_child(piece)
	return board


## The rule at a glance: 5¢ + 5¢ → 10¢.
func _merge_hint(origin: Vector2) -> Control:
	var row := HBoxContainer.new()
	row.position = origin
	row.add_theme_constant_override("separation", 14)
	for part: Variant in [1, "+", 1, "→", 2]:
		if part is int:
			var piece := PieceView.new(part)
			piece.custom_minimum_size = Vector2(88, 88)
			row.add_child(piece)
		else:
			var sign := Label.new()
			sign.text = part
			sign.add_theme_font_size_override("font_size", 48)
			sign.add_theme_color_override("font_color", LINE)
			row.add_child(sign)
	return row

extends SceneTree
## Renders every piece at 200, 80, 56 and 40 px (full detail at 56 and up, simple at 40) into a PNG,
## for art reviews. Opens a window briefly (text and textures need a renderer).
##   $GODOT --path . -s tools/art/contact_sheet.gd -- <out.png>

const SIZES := [200, 80, 56, 40]
const PAD := 16
const PAPER := Color("#f1e6d6")


func _initialize() -> void:
	var coins_w := _row_width(1)
	var bills_w := _row_width(2)
	var vp := SubViewport.new()
	vp.size = Vector2i(
		coins_w + bills_w + PAD * 3, (Pieces.COUNT - Pieces.FIRST_BILL + 1) * 210 + PAD
	)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = PAPER
	bg.size = Vector2(vp.size)
	vp.add_child(bg)
	# Coins on the left, bills on the right; each row shows one piece at every size.
	for t in range(1, Pieces.COUNT + 1):
		var bill := Pieces.is_bill(t)
		var x := PAD + (coins_w + PAD if bill else 0)
		var y := PAD + 210 * (t - Pieces.FIRST_BILL if bill else t - 1)
		for s: int in SIZES:
			var rect := TextureRect.new()
			rect.texture = Pieces.texture(t, s >= 56)
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var w: int = s * (2 if bill else 1)
			rect.position = Vector2(x, y + (200 - s) / 2.0)
			rect.size = Vector2(w, s)
			vp.add_child(rect)
			x += w + PAD / 2
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()


func _row_width(aspect: int) -> int:
	var w := 0
	for s: int in SIZES:
		w += s * aspect + PAD / 2
	return w

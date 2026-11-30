extends "res://tests/screen/screen_test_base.gd"
## Android back, and the layout inside the safe area at every screen size.

var _quits := 0


func _quit() -> void:
	_quits += 1


func _phone(size: Vector2i, safe: Rect2) -> GameScreen:
	var viewport: SubViewport = autofree(SubViewport.new())
	viewport.size = size
	add_child(viewport)
	var screen: GameScreen = load("res://src/screen/game_screen.tscn").instantiate()
	screen.store_path = PATH
	screen.safe_rect_override = safe
	viewport.add_child(screen)
	return screen


func test_back_closes_open_sheet() -> void:
	_quits = 0
	_save_board(_row([1]), [1] as Array[int])
	var screen := _screen()
	screen.quit_handler = _quit
	screen.settings_button().pressed.emit()
	screen.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(_open_sheet_of(screen))
	assert_eq(_quits, 0)


func test_back_asks_then_leaves_with_the_game_saved() -> void:
	_quits = 0
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	screen.quit_handler = _quit
	screen.swipe(Vector2i.LEFT)
	screen.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	var sheet := _open_sheet_of(screen)
	assert_has(_texts(sheet), "Leave Moneditas?")
	_button_in(sheet, "Leave").pressed.emit()
	assert_eq(_quits, 1)
	assert_eq(GameStore.new(PATH).load_game().cells, screen.state.cells)


func test_layout_fits_at_sizes() -> void:
	_save_board(_row([1]), [1] as Array[int])
	for size: Vector2i in SIZES:
		var safe := Rect2(0, 100, size.x, size.y - 180)
		var screen := _phone(size, safe)
		await wait_process_frames(3)
		var parts: Dictionary = screen.layout_parts()
		var rects := {}
		for name: String in parts:
			var rect: Rect2 = (parts[name] as Control).get_global_rect()
			rects[name] = rect
			assert_true(
				safe.encloses(rect), "%s inside the safe area at %s: %s" % [name, size, rect]
			)
		var names := rects.keys()
		for i in names.size():
			for j in range(i + 1, names.size()):
				assert_false(
					(rects[names[i]] as Rect2).intersects(rects[names[j]]),
					"%s and %s overlap at %s" % [names[i], names[j], size]
				)
		var board: Rect2 = rects.board
		assert_almost_eq(board.size.x, board.size.y, 1.0, "board square at %s" % size)
		if size == Vector2i(720, 1280):
			assert_gte(board.size.x, 560.0)
		screen.get_parent().remove_child(screen)
		screen.free()


func test_toast_covers_the_new_game_row() -> void:
	_save_board(_row([1]), [] as Array[int])
	var screen := _phone(Vector2i(720, 1280), Rect2(0, 0, 720, 1280))
	await wait_process_frames(3)
	assert_true(screen.toast.visible)
	assert_eq(screen.toast.get_global_rect(), screen.new_game_button().get_global_rect())
	screen.get_parent().remove_child(screen)
	screen.free()

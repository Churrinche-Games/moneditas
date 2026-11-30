extends "res://tests/screen/screen_test_base.gd"
## The album: one slot per piece, cards for the ones found.


func _host(size: Vector2) -> Control:
	var host := Control.new()
	host.size = size
	add_child_autofree(host)
	return host


func _album(found: Array[int]) -> AlbumView:
	var album := AlbumView.new()
	_host(Vector2(720, 1280)).add_child(album)
	album.show_progress(found)
	return album


func test_missing_slots_show_question_mark() -> void:
	var album := _album([1, 2] as Array[int])
	assert_eq(album.slot(3).text, "?")
	assert_eq(album.slot(3).find_children("*", "PieceView", true, false).size(), 0)


func test_found_slots_show_the_piece_with_its_value_inside() -> void:
	var album := _album([1, 2] as Array[int])
	assert_eq(album.slot(1).text, "", "the value is drawn inside the coin, not under it")
	var views := album.slot(1).find_children("*", "PieceView", true, false)
	assert_eq(views.size(), 1)
	assert_eq((views[0] as PieceView).tier, 1)


func test_card_shows_the_piece_with_its_value() -> void:
	var host := _host(Vector2(720, 1280))
	var sheet := KitSheet.new()
	host.add_child(sheet)
	AlbumView.open_card(sheet, 11)
	var views := sheet.find_children("*", "PieceView", true, false)
	assert_eq(views.size(), 1)
	assert_eq((views[0] as PieceView).tier, 11)


func test_title_counts_the_pieces() -> void:
	assert_has(_texts(_album([1, 2, 5] as Array[int])), "Album 3/17")


func test_found_slot_asks_for_its_card() -> void:
	var album := _album([1, 2] as Array[int])
	watch_signals(album)
	album.slot(2).pressed.emit()
	assert_signal_emitted_with_parameters(album, "card_requested", [2])


func test_missing_slot_does_nothing_on_tap() -> void:
	var album := _album([1] as Array[int])
	watch_signals(album)
	album.slot(5).pressed.emit()
	assert_signal_not_emitted(album, "card_requested")


func test_album_button_opens_it_and_cards_open_over_it() -> void:
	_save_board(_row([1, 2]), [1, 2] as Array[int])
	var screen := _screen()
	screen.album_button().pressed.emit()
	var album := screen.album()
	assert_not_null(album)
	album.slot(2).pressed.emit()
	var sheet := _open_sheet_of(screen)
	assert_has(_texts(sheet), "10 centavos")
	assert_gt(sheet.get_index(), album.get_index())


func test_back_closes_the_card_then_the_album() -> void:
	_save_board(_row([1, 2]), [1, 2] as Array[int])
	var screen := _screen()
	screen.album_button().pressed.emit()
	screen.album().slot(1).pressed.emit()
	screen.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(_open_sheet_of(screen))
	assert_not_null(screen.album())
	screen.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(screen.album())
	assert_null(_open_sheet_of(screen), "no leave question yet")


func test_no_moves_while_the_album_is_open() -> void:
	_save_board(_row([0, 0, 0, 3]), [3] as Array[int])
	var screen := _screen()
	screen.album_button().pressed.emit()
	screen.swipe(Vector2i.LEFT)
	assert_eq(screen.state.cells[3], 3)


func test_album_fits_at_sizes() -> void:
	for size: Vector2i in SIZES:
		var safe := Rect2(0, 100, size.x, size.y - 180)
		var album := AlbumView.new()
		album.area_rect = safe
		_host(size).add_child(album)
		album.show_progress([1] as Array[int])
		await wait_process_frames(2)
		for t in range(1, 18):
			var r := album.slot(t).get_global_rect()
			assert_true(safe.encloses(r) or album.scrolls(), "slot %d at %s" % [t, size])
			assert_gte(r.size.x, 96.0, "slot %d is a good tap size at %s" % [t, size])
		assert_true(safe.encloses(album.close_button().get_global_rect()), "close at %s" % size)

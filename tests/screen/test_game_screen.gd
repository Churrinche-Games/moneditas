extends "res://tests/screen/screen_test_base.gd"
## The main screen: playing, saving, discoveries, the win, game over and new games.

## Rows with no equal neighbours, so a full board of them can't move (row 3's last cell left empty).
const STUCK := [3, 4, 3, 4, 4, 3, 4, 3, 3, 4, 3, 4, 0, 5, 6, 5]


func test_starts_a_game_when_nothing_is_saved() -> void:
	var screen := _screen()
	assert_not_null(screen.state)
	var n := 0
	for t in screen.state.cells:
		if t:
			n += 1
	assert_eq(n, 2)


func test_resumes_the_saved_game() -> void:
	var saved := _save_board(_row([3, 0, 0, 5]))
	var screen := _screen()
	assert_eq(screen.state.cells, saved.cells)


func test_swipe_that_changes_nothing_saves_nothing() -> void:
	_save_board(_row([1, 2]), [1, 2] as Array[int])
	var screen := _screen()
	var before := FileAccess.get_file_as_string(PATH)
	screen.swipe(Vector2i.LEFT)
	assert_eq(FileAccess.get_file_as_string(PATH), before)
	assert_false(screen.board.is_animating())


func test_state_is_saved_before_the_animation_ends() -> void:
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	screen.swipe(Vector2i.RIGHT)
	assert_true(screen.board.is_animating())
	assert_eq(GameStore.new(PATH).load_game().cells, screen.state.cells)
	assert_eq(GameStore.new(PATH).load_progress().found, [1, 2] as Array[int])


func test_score_shows_as_money() -> void:
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	screen.swipe(Vector2i.LEFT)
	assert_has(_texts(screen), "Score  $0.10")


func test_board_swipe_moves_the_game() -> void:
	_save_board(_row([0, 0, 0, 3]), [3] as Array[int])
	var screen := _screen()
	screen.board.swiped.emit(Vector2i.LEFT)
	assert_eq(screen.state.cells[0], 3)


func test_new_piece_shows_a_toast_that_opens_its_card() -> void:
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	assert_eq(screen.toast.queued(), [] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(screen.toast.queued(), [2] as Array[int])
	screen.toast.pressed.emit(2)
	var sheet := _open_sheet_of(screen)
	assert_not_null(sheet)
	assert_has(_texts(sheet), "10 centavos")


func test_toast_goes_away_by_itself() -> void:
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	screen.swipe(Vector2i.LEFT)
	screen.toast.advance(DiscoveryToast.SHOW_TIME + 0.1)
	assert_eq(screen.toast.queued(), [] as Array[int])
	assert_false(screen.toast.visible)


func test_win_shows_once_with_fireworks() -> void:
	_save_board(_row([10, 10]), [1, 2, 10] as Array[int])
	var screen := _screen()
	screen.swipe(Vector2i.LEFT)
	var sheet := _open_sheet_of(screen)
	assert_not_null(sheet)
	assert_has(_texts(sheet), "You won!")
	assert_has(_texts(sheet), "100 pesos")
	assert_not_null(screen.fireworks())
	assert_true(GameStore.new(PATH).load_progress().won_ever)
	assert_eq(screen.toast.queued(), [] as Array[int], "the win replaces the toast")


func test_win_never_repeats_after_a_reload() -> void:
	_save_board(_row([10, 10]), [10, 11] as Array[int], true)
	var screen := _screen()
	screen.swipe(Vector2i.LEFT)
	assert_null(_open_sheet_of(screen))
	assert_null(screen.fireworks())


func test_game_over_sheet_and_best_score() -> void:
	var cells := STUCK.duplicate()
	_save_board(cells, [3, 4, 5, 6] as Array[int])
	var screen := _screen()
	screen.state.score_cents = 12345
	screen.swipe(Vector2i.LEFT)
	assert_true(screen.state.over)
	var sheet := _open_sheet_of(screen)
	assert_has(_texts(sheet), "Game over")
	assert_has(_texts(sheet), "You made $123.45.")
	assert_has(_texts(sheet), "New best!")
	assert_eq(GameStore.new(PATH).load_progress().best_cents, 12345)
	_button_in(sheet, "Play again").pressed.emit()
	assert_false(screen.state.over)
	assert_eq(screen.state.score_cents, 0)


func test_new_game_asks_when_there_is_a_score() -> void:
	_save_board(_row([1, 1]), [1] as Array[int])
	var screen := _screen()
	screen.swipe(Vector2i.LEFT)
	var cells := screen.state.cells.duplicate()
	screen.new_game_button().pressed.emit()
	var sheet := _open_sheet_of(screen)
	assert_has(_texts(sheet), "Start over?")
	_button_in(sheet, "Cancel").pressed.emit()
	assert_eq(screen.state.cells, cells)
	screen.new_game_button().pressed.emit()
	_button_in(_open_sheet_of(screen), "Start over").pressed.emit()
	assert_eq(screen.state.score_cents, 0)


func test_new_game_without_score_starts_at_once() -> void:
	_save_board(_row([1, 2]), [1, 2] as Array[int])
	var screen := _screen()
	screen.new_game_button().pressed.emit()
	assert_null(_open_sheet_of(screen))
	assert_ne(screen.state.cells, PackedInt32Array(_row([1, 2])))


func test_keys_move_but_not_while_a_sheet_is_open() -> void:
	_save_board(_row([0, 0, 0, 3]), [3] as Array[int])
	var screen := _screen()
	screen.settings_button().pressed.emit()
	var key := InputEventKey.new()
	key.keycode = KEY_LEFT
	key.pressed = true
	screen._unhandled_input(key)
	assert_eq(screen.state.cells[3], 3)
	_open_sheet_of(screen).close()
	screen._unhandled_input(key)
	assert_eq(screen.state.cells[0], 3)


func test_album_progress_shows() -> void:
	_save_board(_row([1, 2, 5]), [1, 2, 5] as Array[int])
	var screen := _screen()
	assert_eq(screen.album_button().text, "Album 3/17")


func test_more_games_opens_the_sites_page() -> void:
	_save_board(_row([1]), [1] as Array[int])
	var screen := _screen()
	screen.settings_button().pressed.emit()
	var opened: Array[String] = []
	KitLinks.opener = func(url: String) -> void: opened.append(url)
	for b: Button in _open_sheet_of(screen).find_children("*", "Button", true, false):
		if b.text == tr("KIT_MORE_GAMES"):
			b.pressed.emit()
	KitLinks.opener = OS.shell_open
	assert_eq(opened.size(), 1)
	assert_string_starts_with(
		opened[0], "https://churrinche-games.github.io/mas-juegos/?game=moneditas&store=play&lang="
	)


func test_settings_has_more_games_and_no_support_on_play() -> void:
	_save_board(_row([1]), [1] as Array[int])
	var screen := _screen()
	screen.settings_button().pressed.emit()
	var texts := _texts(_open_sheet_of(screen))
	assert_has(texts, "More games")
	assert_does_not_have(texts, tr("KIT_SUPPORT"))


func test_mute_button_silences_both() -> void:
	_save_board(_row([1]), [1] as Array[int])
	var screen := _screen()
	screen.sound_button().pressed.emit()
	assert_false(screen.sound.effects_on)
	assert_false(screen.sound.music_on)
	assert_true(GameStore.new(PATH).settings().muted)

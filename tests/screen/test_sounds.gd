extends "res://tests/screen/screen_test_base.gd"
## What each turn sounds like.

var _played: Array[StringName] = []


func _record(effect: StringName) -> void:
	_played.append(effect)


func _listening(cells: Array, found: Array[int]) -> GameScreen:
	_save_board(cells, found)
	var screen := _screen()
	_played.clear()
	screen.sound.played.connect(_record)
	return screen


func test_every_effect_is_loaded() -> void:
	var screen := _listening(_row([1]), [1] as Array[int])
	for effect in GameScreen.effects():
		screen.sound.play(effect)
	assert_eq(_played, GameScreen.effects())


func test_merge_plays_its_new_tier() -> void:
	var screen := _listening(_row([3, 3]), [1, 2, 3, 4] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"merge_4"] as Array[StringName])


func test_two_merges_play_the_highest() -> void:
	var screen := _listening(_row([3, 3, 6, 6]), [1, 2, 3, 4, 6, 7] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"merge_7"] as Array[StringName])


func test_a_slide_without_merge_plays_slide() -> void:
	var screen := _listening(_row([0, 0, 0, 3]), [1, 2, 3] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"slide"] as Array[StringName])


func test_no_sound_when_nothing_moves() -> void:
	var screen := _listening(_row([1, 2]), [1, 2] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [] as Array[StringName])


func test_a_new_piece_also_chimes() -> void:
	var screen := _listening(_row([3, 3]), [1, 2, 3] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"merge_4", &"discover"] as Array[StringName])


func test_the_win_plays_win_and_pops() -> void:
	var screen := _listening(_row([10, 10]), [1, 2, 10] as Array[int])
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"merge_11", &"win"] as Array[StringName])
	screen.fireworks().advance(KitFireworks.length())
	assert_eq(_played.count(&"pop"), KitFireworks.BURSTS)


func test_game_over_plays_over() -> void:
	var screen := _listening(
		[3, 4, 3, 4, 4, 3, 4, 3, 3, 4, 3, 4, 0, 5, 6, 5], [1, 2, 3, 4, 5, 6] as Array[int]
	)
	screen.swipe(Vector2i.LEFT)
	assert_eq(_played, [&"slide", &"over"] as Array[StringName])


func test_music_plays_when_on() -> void:
	var screen := _listening(_row([1]), [1] as Array[int])
	assert_true(screen.sound.music_on)

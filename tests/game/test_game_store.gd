extends GutTest
## Everything Moneditas keeps between sessions.

const DIR := "user://test_store"
const PATH := DIR + "/store.json"


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(PATH + f)


func _write_raw(data: Dictionary) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": GameStore.VERSION, "data": data}))
	f.close()


func test_no_save_means_no_game_and_empty_progress() -> void:
	var store := GameStore.new(PATH)
	assert_null(store.load_game())
	assert_eq(store.load_progress().found, [] as Array[int])


func test_game_round_trip_keeps_the_spawns() -> void:
	var a := GameState.new_game(123456)
	a.move(Vector2i.LEFT)
	a.move(Vector2i.UP)
	GameStore.new(PATH).save_game(a)
	var b := GameStore.new(PATH).load_game()
	assert_eq(b.cells, a.cells)
	assert_eq(b.score_cents, a.score_cents)
	assert_eq(b.rng_state, a.rng_state)
	for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		a.move(dir)
		b.move(dir)
	assert_eq(b.cells, a.cells)


func test_progress_round_trip() -> void:
	var p := Progress.new()
	p.found = [1, 2, 5] as Array[int]
	p.won_ever = true
	p.best_cents = 123450
	GameStore.new(PATH).save_progress(p)
	var q := GameStore.new(PATH).load_progress()
	assert_eq(q.found, [1, 2, 5] as Array[int])
	assert_true(q.won_ever)
	assert_eq(q.best_cents, 123450)


func test_broken_game_loads_null_but_keeps_progress() -> void:
	_write_raw(
		{
			"game": {"cells": [1, 2, 3], "score_cents": 0, "over": false, "seed": 1, "rng": "1"},
			"progress": {"found": [1, 2, 3], "won_ever": false, "best_cents": 500},
		}
	)
	var store := GameStore.new(PATH)
	assert_null(store.load_game())
	assert_eq(store.load_progress().found, [1, 2, 3] as Array[int])
	assert_eq(store.load_progress().best_cents, 500)


func test_tier_out_of_range_loads_null() -> void:
	var cells := []
	cells.resize(16)
	cells.fill(0)
	cells[3] = 18
	_write_raw({"game": {"cells": cells, "score_cents": 0, "over": false, "seed": 1, "rng": "1"}})
	assert_null(GameStore.new(PATH).load_game())


func test_progress_ignores_tiers_out_of_range() -> void:
	_write_raw({"progress": {"found": [0, 3, 99, 3], "won_ever": false, "best_cents": 0}})
	assert_eq(GameStore.new(PATH).load_progress().found, [3] as Array[int])


func test_finished_game_is_not_resumed() -> void:
	var s := GameState.new_game(1)
	s.over = true
	GameStore.new(PATH).save_game(s)
	assert_null(GameStore.new(PATH).load_game())


func test_clear_game() -> void:
	var store := GameStore.new(PATH)
	store.save_game(GameState.new_game(1))
	store.clear_game()
	assert_null(GameStore.new(PATH).load_game())


func test_settings_defaults_fill_missing_keys() -> void:
	_write_raw({"settings": {"music": false}})
	var s := GameStore.new(PATH).settings()
	assert_false(s.music)
	assert_true(s.effects)
	assert_eq(s.language, "")
	GameStore.new(PATH).set_setting("muted", true)
	assert_true(GameStore.new(PATH).settings().muted)


func test_confirm_only_with_score() -> void:
	var s := GameState.new_game(1)
	assert_false(GameStore.needs_confirm_to_discard(s))
	s.score_cents = 10
	assert_true(GameStore.needs_confirm_to_discard(s))
	s.over = true
	assert_false(GameStore.needs_confirm_to_discard(s))

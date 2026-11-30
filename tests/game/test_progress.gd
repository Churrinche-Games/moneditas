extends GutTest
## What a player keeps across games: the album, the win, the best score.


func _state(cells: Array) -> GameState:
	var s := GameState.new_game(1)
	s.cells = PackedInt32Array(cells)
	return s


func test_record_returns_new_tiers_once() -> void:
	var p := Progress.new()
	var s := _state([2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1])
	assert_eq(p.record(s), [1, 2] as Array[int])
	assert_eq(p.record(s), [] as Array[int])
	assert_eq(p.found, [1, 2] as Array[int])


func test_found_stays_sorted() -> void:
	var p := Progress.new()
	p.record(_state([5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]))
	p.record(_state([1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]))
	assert_eq(p.found, [1, 5] as Array[int])


func test_take_win_fires_once() -> void:
	var p := Progress.new()
	assert_false(p.take_win())
	p.record(_state([11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]))
	assert_true(p.take_win())
	assert_true(p.won_ever)
	assert_false(p.take_win())


func test_take_win_never_after_a_reload() -> void:
	var p := Progress.new()
	p.won_ever = true
	p.record(_state([11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]))
	assert_false(p.take_win())


func test_record_score_keeps_best() -> void:
	var p := Progress.new()
	assert_true(p.record_score(100))
	assert_false(p.record_score(50))
	assert_false(p.record_score(100))
	assert_true(p.record_score(101))
	assert_eq(p.best_cents, 101)

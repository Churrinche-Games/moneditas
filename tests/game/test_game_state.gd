extends GutTest
## One game: moves, score, spawns, game over.


func _count(cells: PackedInt32Array) -> int:
	var n := 0
	for t in cells:
		if t:
			n += 1
	return n


## A state with the given cells and a fixed rng.
func _with(cells: Array) -> GameState:
	var s := GameState.new_game(5)
	s.cells = PackedInt32Array(cells)
	return s


func test_new_game_has_two_pieces_of_tier_1_or_2() -> void:
	for seed_value in 30:
		var s := GameState.new_game(seed_value)
		assert_eq(_count(s.cells), 2)
		for t in s.cells:
			assert_true(t in [0, 1, 2])
		assert_eq(s.score_cents, 0)
		assert_false(s.over)


func test_move_that_changes_nothing_spawns_nothing() -> void:
	var s := _with([1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	var before := s.cells.duplicate()
	var turn := s.move(Vector2i.LEFT)
	assert_false(turn.move.moved)
	assert_eq(turn.spawned, {})
	assert_eq(s.cells, before)
	assert_eq(s.score_cents, 0)


func test_move_adds_score_and_spawns_one() -> void:
	var s := _with([1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	var turn := s.move(Vector2i.LEFT)
	assert_eq(s.score_cents, 10)
	assert_eq(_count(s.cells), 2)
	assert_eq(s.cells[turn.spawned.cell], turn.spawned.tier)
	assert_eq(s.cells[0], 2)


func test_reload_continues_the_same_spawns() -> void:
	var dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]
	var a := GameState.new_game(99)
	for i in 10:
		a.move(dirs[i % 4])
	var b := GameState.from_dict(a.to_dict())
	for i in range(10, 20):
		a.move(dirs[i % 4])
		b.move(dirs[i % 4])
	assert_eq(b.cells, a.cells)
	assert_eq(b.score_cents, a.score_cents)


func test_over_when_no_move_left() -> void:
	# Sliding left leaves one hole at the end of the last row; the spawn (5¢ or 10¢) fills it next to
	# a 5 and under a 4, so nothing can move after it.
	var s := _with([3, 4, 3, 4, 4, 3, 4, 3, 3, 4, 3, 4, 0, 5, 6, 5])
	assert_false(s.over)
	s.move(Vector2i.LEFT)
	assert_true(s.over)


func test_tiers_present() -> void:
	var s := _with([1, 0, 3, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1])
	assert_eq(s.tiers_present(), [1, 3] as Array[int])

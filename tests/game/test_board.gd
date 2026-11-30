extends GutTest
## Sliding and merging on the 4×4 board (the 2048 rules).


## A board from four rows.
func _b(rows: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for r: Array in rows:
		for v: int in r:
			out.append(v)
	return out


func _row(row: Array) -> PackedInt32Array:
	return _b([row, [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]])


func _first_row(cells: PackedInt32Array) -> Array:
	return Array(cells.slice(0, 4))


func test_slide_left_merges_pairs_once() -> void:
	var m := Board.slide(_row([1, 1, 1, 1]), Vector2i.LEFT)
	assert_eq(_first_row(m.cells), [2, 2, 0, 0])
	assert_eq(m.gained_cents, 20)
	assert_eq(_first_row(Board.slide(_row([1, 1, 1, 0]), Vector2i.LEFT).cells), [2, 1, 0, 0])
	assert_eq(_first_row(Board.slide(_row([2, 1, 1, 0]), Vector2i.LEFT).cells), [2, 2, 0, 0])
	assert_eq(_first_row(Board.slide(_row([1, 0, 1, 2]), Vector2i.LEFT).cells), [2, 2, 0, 0])


func test_slide_reports_steps() -> void:
	var m := Board.slide(_row([0, 0, 0, 1]), Vector2i.LEFT)
	assert_eq(_first_row(m.cells), [1, 0, 0, 0])
	assert_eq(m.steps, [{"from": 3, "to": 0}] as Array[Dictionary])
	assert_true(m.moved)


func test_merge_steps_include_both_pieces() -> void:
	var m := Board.slide(_row([0, 1, 0, 1]), Vector2i.LEFT)
	assert_eq(m.steps, [{"from": 1, "to": 0}, {"from": 3, "to": 0}] as Array[Dictionary])


func test_slide_each_direction() -> void:
	var start := _b([[1, 0, 0, 1], [0, 2, 0, 0], [0, 2, 0, 0], [3, 0, 0, 0]])
	assert_eq(
		Board.slide(start, Vector2i.RIGHT).cells,
		_b([[0, 0, 0, 2], [0, 0, 0, 2], [0, 0, 0, 2], [0, 0, 0, 3]])
	)
	assert_eq(
		Board.slide(start, Vector2i.UP).cells,
		_b([[1, 3, 0, 1], [3, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]])
	)
	assert_eq(
		Board.slide(start, Vector2i.DOWN).cells,
		_b([[0, 0, 0, 0], [0, 0, 0, 0], [1, 0, 0, 0], [3, 3, 0, 1]])
	)


func test_down_merges_nearest_the_bottom_first() -> void:
	var start := _b([[1, 0, 0, 0], [1, 0, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]])
	assert_eq(
		Board.slide(start, Vector2i.DOWN).cells,
		_b([[0, 0, 0, 0], [0, 0, 0, 0], [1, 0, 0, 0], [2, 0, 0, 0]])
	)


func test_no_change_is_not_moved() -> void:
	var start := _b([[1, 2, 3, 4], [4, 3, 2, 1], [1, 2, 3, 4], [4, 3, 2, 1]])
	var m := Board.slide(start, Vector2i.LEFT)
	assert_false(m.moved)
	assert_eq(m.gained_cents, 0)
	assert_eq(m.steps, [] as Array[Dictionary])
	assert_eq(m.cells, start)


func test_merge_reports_new_tier() -> void:
	var m := Board.slide(_row([10, 10, 0, 0]), Vector2i.LEFT)
	assert_eq(m.merges, [{"cell": 0, "tier": 11}] as Array[Dictionary])
	assert_eq(m.gained_cents, 10000)


func test_top_tier_never_merges() -> void:
	var m := Board.slide(_row([17, 17, 0, 0]), Vector2i.LEFT)
	assert_eq(_first_row(m.cells), [17, 17, 0, 0])
	assert_false(m.moved)


func test_slide_does_not_change_its_input() -> void:
	var start := _row([0, 0, 0, 1])
	Board.slide(start, Vector2i.LEFT)
	assert_eq(_first_row(start), [0, 0, 0, 1])


func test_can_move() -> void:
	var stuck := _b([[1, 2, 3, 4], [4, 3, 2, 1], [1, 2, 3, 4], [4, 3, 2, 1]])
	assert_false(Board.can_move(stuck))
	var pair := stuck.duplicate()
	pair[1] = 1
	assert_true(Board.can_move(pair))
	var vertical := stuck.duplicate()
	vertical[4] = 1
	assert_true(Board.can_move(vertical))
	var hole := stuck.duplicate()
	hole[15] = 0
	assert_true(Board.can_move(hole))


func test_spawn_odds_and_place() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var empty := PackedInt32Array()
	empty.resize(16)
	var tens := 0
	for i in 10000:
		var s := Board.spawn(empty, rng)
		assert_true(s.tier == 1 or s.tier == 2)
		if s.tier == 2:
			tens += 1
	assert_between(tens / 10000.0, 0.08, 0.12)


func test_spawn_only_on_empty_cells() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var cells := _b([[1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 0, 1], [1, 1, 1, 1]])
	for i in 20:
		assert_eq(Board.spawn(cells, rng).cell, 10)
	cells[10] = 1
	assert_eq(Board.spawn(cells, rng), {})

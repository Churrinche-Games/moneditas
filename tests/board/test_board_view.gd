extends GutTest
## The board on screen: cells, swipes and the turn animation.


func _view() -> BoardView:
	var v := BoardView.new()
	v.size = Vector2(600, 600)
	add_child_autofree(v)
	return v


func _cells(list: Array) -> PackedInt32Array:
	return PackedInt32Array(list)


func _mouse(pressed: bool, at: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = at
	return e


func test_cell_rects_tile_the_square() -> void:
	var v := _view()
	var first := v.cell_rect(0)
	for c in 16:
		var r := v.cell_rect(c)
		assert_eq(r.size, first.size)
		assert_true(Rect2(Vector2.ZERO, v.size).encloses(r), "cell %d inside" % c)
		for d in range(c + 1, 16):
			assert_false(r.intersects(v.cell_rect(d)), "cells %d and %d apart" % [c, d])
	assert_gt(v.cell_rect(1).position.x, first.position.x)
	assert_gt(v.cell_rect(4).position.y, first.position.y)


func test_board_stays_square_and_centred_in_a_wide_view() -> void:
	var v := _view()
	v.size = Vector2(900, 600)
	var r0 := v.cell_rect(0)
	var r15 := v.cell_rect(15)
	assert_almost_eq(r0.position.x - 0.0, 900.0 - r15.end.x, 0.01)
	assert_almost_eq(r15.end.x - r0.position.x, r15.end.y - r0.position.y, 0.01)


func test_show_cells_draws_without_animating() -> void:
	var v := _view()
	v.show_cells(_cells([1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9]))
	assert_false(v.is_animating())
	assert_eq(v.shown_cells()[15], 9)


func test_play_turn_finishes_and_emits() -> void:
	var v := _view()
	var s := GameState.new_game(3)
	s.cells = _cells([1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	v.show_cells(s.cells)
	var turn := s.move(Vector2i.RIGHT)
	watch_signals(v)
	v.play_turn(turn)
	assert_true(v.is_animating())
	v.advance(BoardView.SLIDE_TIME)
	assert_true(v.is_animating())
	v.advance(BoardView.POP_TIME)
	assert_false(v.is_animating())
	assert_signal_emitted(v, "turn_shown")
	assert_eq(v.shown_cells(), s.cells)


func test_second_turn_snaps_the_first() -> void:
	var v := _view()
	var s := GameState.new_game(3)
	s.cells = _cells([1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	v.show_cells(s.cells)
	var first := s.move(Vector2i.RIGHT)
	var after_first := s.cells.duplicate()
	v.play_turn(first)
	v.advance(0.01)
	watch_signals(v)
	var second := s.move(Vector2i.LEFT)
	v.play_turn(second)
	assert_signal_emit_count(v, "turn_shown", 1)
	assert_ne(after_first, s.cells)
	v.advance(1.0)
	assert_eq(v.shown_cells(), s.cells)


func test_swipe_emits_a_direction() -> void:
	var v := _view()
	watch_signals(v)
	v._gui_input(_mouse(true, Vector2(100, 300)))
	v._gui_input(_mouse(false, Vector2(400, 320)))
	assert_signal_emitted_with_parameters(v, "swiped", [Vector2i.RIGHT])


func test_short_drag_is_not_a_swipe() -> void:
	var v := _view()
	watch_signals(v)
	v._gui_input(_mouse(true, Vector2(100, 300)))
	v._gui_input(_mouse(false, Vector2(110, 300)))
	assert_signal_not_emitted(v, "swiped")


func test_piece_rect_is_round_for_coins_and_wide_for_bills() -> void:
	var v := _view()
	var coin := v.piece_rect(0, 3)
	var bill := v.piece_rect(0, 12)
	assert_almost_eq(coin.size.x, coin.size.y, 0.01)
	assert_gt(bill.size.x, bill.size.y * 1.6)
	assert_true(v.cell_rect(0).encloses(coin))
	assert_true(v.cell_rect(0).encloses(bill))

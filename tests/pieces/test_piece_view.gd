extends GutTest
## One piece drawn with its value inside, as on the board: used by the album, the card and the toast.


func _view(tier: int, size: Vector2) -> PieceView:
	var v := PieceView.new(tier)
	v.size = size
	add_child_autofree(v)
	return v


func test_coin_fits_square_and_centred() -> void:
	var r := _view(3, Vector2(200, 100)).piece_rect()
	assert_almost_eq(r.size.x, r.size.y, 0.01)
	assert_almost_eq(r.size.y, 100.0, 0.01)
	assert_almost_eq(r.get_center().x, 100.0, 0.01)


func test_bill_fits_two_by_one() -> void:
	var r := _view(12, Vector2(100, 100)).piece_rect()
	assert_almost_eq(r.size.x, 100.0, 0.01)
	assert_almost_eq(r.size.y, 50.0, 0.01)
	assert_almost_eq(r.get_center().y, 50.0, 0.01)


func test_label_sits_inside_the_piece() -> void:
	for tier in [1, 8, 9, 17]:
		var v := _view(tier, Vector2(160, 160))
		var r := v.piece_rect()
		var at := PieceView.label_position(r, tier, 20.0)
		assert_true(r.has_point(at), "tier %d label at %s inside %s" % [tier, at, r])


func test_bill_value_stays_in_the_free_right_side() -> void:
	for tier in range(Pieces.FIRST_BILL, Pieces.COUNT + 1):
		var r := Rect2(0, 0, 440, 220)
		var font_size := PieceView.label_size(r, tier)
		var w := (
			ThemeDB
			. fallback_font
			. get_string_size(Pieces.label(tier), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
			. x
		)
		var at := PieceView.label_position(r, tier, w)
		assert_gte(at.x, r.size.x * PieceView.BILL_FREE_FROM, "tier %d starts at %s" % [tier, at.x])

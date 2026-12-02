extends GutTest
## The gameplay clip's script (tools/clip): a seeded board and timed swipes that merge every time
## and end on the $100 bill, with short captions in both languages (docs: kit gameplay-clip.md).

const Plan := preload("res://tools/clip/clip_plan.gd")


func _top_merge(turn: GameState.Turn) -> int:
	var top := 0
	for m: Dictionary in turn.move.merges:
		top = maxi(top, m.tier)
	return top


func test_every_swipe_merges() -> void:
	var turns := Plan.play()
	assert_eq(turns.size(), Plan.SWIPES.size())
	for t in turns:
		assert_true(t.move.moved)
		assert_gt(t.move.merges.size(), 0)


func test_the_first_merge_lands_within_three_seconds() -> void:
	assert_lt(float(Plan.SWIPES[0].at) + BoardView.SLIDE_TIME + BoardView.POP_TIME, 3.0)


func test_the_merges_climb_to_the_100_bill_on_the_last_swipe() -> void:
	var turns := Plan.play()
	for i in turns.size() - 1:
		assert_lt(_top_merge(turns[i]), Pieces.WIN_TIER)
	assert_eq(_top_merge(turns[-1]), Pieces.WIN_TIER)
	var climb := turns.slice(turns.size() - 4).map(_top_merge)
	assert_eq(climb, [8, 9, 10, 11])


func test_the_game_is_not_over_during_the_clip() -> void:
	var turns := Plan.play()
	var state := Plan.start_state()
	for t in turns.size():
		state.move(Plan.SWIPES[t].dir)
		assert_false(state.over)


func test_the_clip_is_15_to_30_seconds_with_swipes_in_order() -> void:
	assert_between(Plan.LENGTH, 15.0, 30.0)
	var last := 0.0
	for s: Dictionary in Plan.SWIPES:
		assert_gt(float(s.at), last)
		last = s.at
	assert_lt(last, Plan.LENGTH - 5.0, "time for the win's payoff")


func test_captions_are_short_in_both_languages_and_never_overlap() -> void:
	var last_end := 0.0
	for c: Dictionary in Plan.CAPTIONS:
		assert_gte(float(c.from), last_end)
		assert_gt(float(c.to), float(c.from))
		assert_lte(float(c.to), Plan.LENGTH)
		last_end = c.to
		for lang in ["es", "en"]:
			assert_between(String(c[lang]).length(), 1, 32)


func test_caption_at_picks_the_caption_showing_then() -> void:
	var first: Dictionary = Plan.CAPTIONS[0]
	assert_eq(Plan.caption_at(float(first.from)), first)
	assert_eq(Plan.caption_at(Plan.LENGTH + 1.0), {})


func test_the_album_caption_starts_after_the_album_opens_and_sits_low() -> void:
	var last: Dictionary = Plan.CAPTIONS[-1]
	assert_gt(float(last.from), Plan.OPEN_ALBUM_AT, "the album's title is under the top caption")
	assert_true(last.get("low", false))


func test_the_win_card_closes_after_its_fireworks_then_the_album_opens() -> void:
	var win_at := float(Plan.SWIPES[-1].at)
	assert_gte(Plan.CLOSE_WIN_AT, win_at + KitFireworks.length())
	assert_gt(Plan.OPEN_ALBUM_AT, Plan.CLOSE_WIN_AT)
	assert_lte(Plan.OPEN_ALBUM_AT, Plan.LENGTH - 3.0, "the album stays a few seconds")

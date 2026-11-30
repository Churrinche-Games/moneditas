extends GutTest
## The 17 pieces: values, labels and kinds.


func test_there_are_17_and_the_win_is_the_100_bill() -> void:
	assert_eq(Pieces.COUNT, 17)
	assert_eq(Pieces.IDS.size(), 17)
	assert_eq(Pieces.value_cents(Pieces.WIN_TIER), 10000)


func test_values() -> void:
	assert_eq(Pieces.value_cents(1), 5)
	assert_eq(Pieces.value_cents(11), 10000)
	assert_eq(Pieces.value_cents(17), 2000000)
	var expected := [
		5,
		10,
		25,
		50,
		100,
		200,
		500,
		1000,
		2000,
		5000,
		10000,
		20000,
		50000,
		100000,
		200000,
		1000000,
		2000000
	]
	for t in range(1, 18):
		assert_eq(Pieces.value_cents(t), expected[t - 1], "tier %d" % t)


func test_labels() -> void:
	assert_eq(Pieces.label(1), "5¢")
	assert_eq(Pieces.label(3), "25¢")
	assert_eq(Pieces.label(5), "$1")
	assert_eq(Pieces.label(11), "$100")
	assert_eq(Pieces.label(17), "$20000")


func test_coins_then_bills() -> void:
	assert_false(Pieces.is_bill(8))
	assert_true(Pieces.is_bill(Pieces.FIRST_BILL))
	assert_eq(Pieces.FIRST_BILL, 9)
	assert_true(Pieces.is_bill(17))


func test_every_tier_has_an_ink() -> void:
	for t in range(1, 18):
		assert_eq(Pieces.ink(t).a, 1.0)


func test_art_paths() -> void:
	assert_eq(Pieces.art_path(3, true), "res://src/pieces/art/c25-full.svg")
	assert_eq(Pieces.art_path(17, false), "res://src/pieces/art/b20000-simple.svg")


func test_text_keys() -> void:
	assert_eq(Pieces.name_key(3), "PIECE_C25_NAME")
	assert_eq(Pieces.motif_key(11), "PIECE_B100_MOTIF")
	assert_eq(Pieces.card_key(17), "PIECE_B20000_CARD")


func test_every_piece_has_its_texts_in_both_languages() -> void:
	for lang in ["es", "en"]:
		TranslationServer.set_locale(lang)
		for t in range(1, 18):
			for key in [Pieces.name_key(t), Pieces.motif_key(t), Pieces.card_key(t)]:
				assert_ne(String(TranslationServer.translate(key)), key, "%s in %s" % [key, lang])
	TranslationServer.set_locale("en")


func test_textures_stay_loaded_between_calls() -> void:
	var first := Pieces.texture(1, true)
	var rid := first.get_rid()
	first = null
	assert_same(Pieces.texture(1, true), Pieces.texture(1, true))
	assert_eq(Pieces.texture(1, true).get_rid(), rid)

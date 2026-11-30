extends GutTest
## Swipes and keys become one of the four directions.


func test_clear_swipes() -> void:
	assert_eq(Swipe.direction(Vector2(100, 10)), Vector2i.RIGHT)
	assert_eq(Swipe.direction(Vector2(-5, -90)), Vector2i.UP)
	assert_eq(Swipe.direction(Vector2(-120, 30)), Vector2i.LEFT)
	assert_eq(Swipe.direction(Vector2(0, 60)), Vector2i.DOWN)


func test_short_or_diagonal_swipes_do_nothing() -> void:
	assert_eq(Swipe.direction(Vector2(30, 0)), Vector2i.ZERO)
	assert_eq(Swipe.direction(Vector2(20, 20)), Vector2i.ZERO)
	assert_eq(Swipe.direction(Vector2(80, 60)), Vector2i.ZERO)


func test_keys() -> void:
	assert_eq(Swipe.key_direction(KEY_A), Vector2i.LEFT)
	assert_eq(Swipe.key_direction(KEY_LEFT), Vector2i.LEFT)
	assert_eq(Swipe.key_direction(KEY_W), Vector2i.UP)
	assert_eq(Swipe.key_direction(KEY_DOWN), Vector2i.DOWN)
	assert_eq(Swipe.key_direction(KEY_D), Vector2i.RIGHT)
	assert_eq(Swipe.key_direction(KEY_X), Vector2i.ZERO)

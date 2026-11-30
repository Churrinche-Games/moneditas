class_name Swipe
extends RefCounted
## Turns a swipe (or a key) into one of the four directions.

## Canvas units on the 720-wide base canvas.
const MIN_DISTANCE := 48.0
## The main axis must be this many times the other one, so diagonals do nothing.
const DOMINANCE := 1.5
const _KEYS := {
	KEY_LEFT: Vector2i.LEFT,
	KEY_A: Vector2i.LEFT,
	KEY_RIGHT: Vector2i.RIGHT,
	KEY_D: Vector2i.RIGHT,
	KEY_UP: Vector2i.UP,
	KEY_W: Vector2i.UP,
	KEY_DOWN: Vector2i.DOWN,
	KEY_S: Vector2i.DOWN,
}


static func direction(delta: Vector2) -> Vector2i:
	if delta.length() < MIN_DISTANCE:
		return Vector2i.ZERO
	var ax := absf(delta.x)
	var ay := absf(delta.y)
	if ax >= ay * DOMINANCE:
		return Vector2i.RIGHT if delta.x > 0 else Vector2i.LEFT
	if ay >= ax * DOMINANCE:
		return Vector2i.DOWN if delta.y > 0 else Vector2i.UP
	return Vector2i.ZERO


static func key_direction(keycode: Key) -> Vector2i:
	return _KEYS.get(keycode, Vector2i.ZERO)

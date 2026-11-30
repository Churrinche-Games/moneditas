class_name Board
extends RefCounted
## The 2048 rules on a 4×4 board of tiers (0 empty). Cells are indexed row * 4 + col.


## The result of one slide.
class Move:
	extends RefCounted
	var cells: PackedInt32Array
	var moved := false
	var gained_cents := 0
	## {"from": int, "to": int} for every piece that travels, both pieces of a merge included.
	var steps: Array[Dictionary] = []
	## {"cell": int, "tier": int} for every piece a merge makes.
	var merges: Array[Dictionary] = []


const SIZE := 4
const _SPAWN_FIRST_ODDS := 0.9


## Slides every piece towards dir; equal neighbours merge once, nearest the wall first.
static func slide(cells: PackedInt32Array, dir: Vector2i) -> Move:
	var m := Move.new()
	m.cells = cells.duplicate()
	for line in SIZE:
		_slide_line(m, _line(line, dir))
	m.moved = m.cells != cells
	return m


## The cell indices of one row or column, starting at the wall pieces slide towards.
static func _line(line: int, dir: Vector2i) -> PackedInt32Array:
	var out := PackedInt32Array()
	for k in SIZE:
		var pos := SIZE - 1 - k if dir == Vector2i.RIGHT or dir == Vector2i.DOWN else k
		if dir.y == 0:
			out.append(line * SIZE + pos)
		else:
			out.append(pos * SIZE + line)
	return out


static func _slide_line(m: Move, idx: PackedInt32Array) -> void:
	var target := 0
	var can_merge := false
	for k in SIZE:
		var tier := m.cells[idx[k]]
		if tier == 0:
			continue
		m.cells[idx[k]] = 0
		if can_merge and m.cells[idx[target - 1]] == tier and tier < Pieces.COUNT:
			var to := idx[target - 1]
			m.cells[to] = tier + 1
			m.gained_cents += Pieces.value_cents(tier + 1)
			m.merges.append({"cell": to, "tier": tier + 1})
			m.steps.append({"from": idx[k], "to": to})
			can_merge = false
			continue
		m.cells[idx[target]] = tier
		if k != target:
			m.steps.append({"from": idx[k], "to": idx[target]})
		target += 1
		can_merge = true


static func can_move(cells: PackedInt32Array) -> bool:
	for c in cells.size():
		if cells[c] == 0:
			return true
		var col := c % SIZE
		if col < SIZE - 1 and cells[c + 1] == cells[c] and cells[c] < Pieces.COUNT:
			return true
		if c + SIZE < cells.size() and cells[c + SIZE] == cells[c] and cells[c] < Pieces.COUNT:
			return true
	return false


## Where and what the next piece is ({"cell", "tier"}), or {} when the board is full. 5¢ nine
## times in ten, else 10¢. Does not change cells.
static func spawn(cells: PackedInt32Array, rng: RandomNumberGenerator) -> Dictionary:
	var empty := PackedInt32Array()
	for c in cells.size():
		if cells[c] == 0:
			empty.append(c)
	if empty.is_empty():
		return {}
	var cell := empty[rng.randi() % empty.size()]
	var tier := 1 if rng.randf() < _SPAWN_FIRST_ODDS else 2
	return {"cell": cell, "tier": tier}

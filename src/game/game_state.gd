class_name GameState
extends RefCounted
## One game: the board, the score and the spawn rng, which continues from its saved state so a
## reloaded game plays on exactly as the uninterrupted one would.


## What one swipe did.
class Turn:
	extends RefCounted
	var move: Board.Move
	## {"cell", "tier"} of the new piece; {} when nothing moved.
	var spawned: Dictionary = {}


var cells := PackedInt32Array()
var score_cents := 0
var over := false
var seed := 0
var rng_state := 0


static func new_game(seed_value: int) -> GameState:
	var s := GameState.new()
	s.seed = seed_value
	s.cells.resize(Board.SIZE * Board.SIZE)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in 2:
		var p := Board.spawn(s.cells, rng)
		s.cells[p.cell] = p.tier
	s.rng_state = rng.state
	return s


func move(dir: Vector2i) -> Turn:
	var turn := Turn.new()
	turn.move = Board.slide(cells, dir)
	if not turn.move.moved:
		return turn
	cells = turn.move.cells.duplicate()
	score_cents += turn.move.gained_cents
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	rng.state = rng_state
	turn.spawned = Board.spawn(cells, rng)
	rng_state = rng.state
	if turn.spawned:
		cells[turn.spawned.cell] = turn.spawned.tier
	over = not Board.can_move(cells)
	return turn


## The distinct tiers on the board, ascending.
func tiers_present() -> Array[int]:
	var out: Array[int] = []
	for t in cells:
		if t and t not in out:
			out.append(t)
	out.sort()
	return out


## The rng state is a 64-bit int, kept as a string because JSON numbers lose its low bits.
func to_dict() -> Dictionary:
	return {
		"cells": Array(cells),
		"score_cents": score_cents,
		"over": over,
		"seed": seed,
		"rng": str(rng_state),
	}


static func from_dict(d: Dictionary) -> GameState:
	var s := GameState.new()
	s.cells = PackedInt32Array(d.cells)
	s.score_cents = d.score_cents
	s.over = d.over
	s.seed = d.seed
	s.rng_state = String(d.rng).to_int()
	return s

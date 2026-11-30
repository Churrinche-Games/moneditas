class_name Progress
extends RefCounted
## What a player keeps across games: the pieces found (the album), whether they ever made the $100
## bill, and the best score.

var found: Array[int] = []
var won_ever := false
var best_cents := 0


## Adds the board's tiers not found yet and returns them, ascending.
func record(state: GameState) -> Array[int]:
	var added: Array[int] = []
	for t in state.tiers_present():
		if t not in found:
			found.append(t)
			added.append(t)
	found.sort()
	return added


## True only the first time the $100 bill is in the album; marks the win as taken.
func take_win() -> bool:
	if won_ever or Pieces.WIN_TIER not in found:
		return false
	won_ever = true
	return true


## True when cents beats the best score (which it then becomes).
func record_score(cents: int) -> bool:
	if cents <= best_cents:
		return false
	best_cents = cents
	return true

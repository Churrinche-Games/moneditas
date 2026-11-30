class_name GameStore
extends RefCounted
## Everything Moneditas keeps between sessions, in one versioned file (the kit's SaveStore): the game
## in progress, the progress (album, win, best score) and the settings.

const VERSION := 1
## language: "" follows the device (see KitLanguage).
const DEFAULT_SETTINGS := {"language": "", "music": true, "effects": true, "muted": false}

var _store: SaveStore
var _data: Dictionary


func _init(path: String = "user://moneditas.json") -> void:
	_store = SaveStore.new(path, VERSION)
	_data = _store.load_data(_defaults())


static func _defaults() -> Dictionary:
	return {
		"game": {"cells": [0], "score_cents": 0, "over": false, "seed": 0, "rng": ""},
		"progress": {"found": [0], "won_ever": false, "best_cents": 0},
		"settings": DEFAULT_SETTINGS.duplicate(),
	}


func save_game(s: GameState) -> void:
	_data.game = s.to_dict()
	_save()


## The saved game, or null when there is none, it is over, or it doesn't make sense.
func load_game() -> GameState:
	var g: Dictionary = _data.game
	var cells: Array = g.cells
	if cells.size() != Board.SIZE * Board.SIZE or g.over or not String(g.rng).is_valid_int():
		return null
	for t: int in cells:
		if t < 0 or t > Pieces.COUNT:
			return null
	return GameState.from_dict(g)


func clear_game() -> void:
	_data.game = _defaults().game
	_save()


func save_progress(p: Progress) -> void:
	_data.progress = {"found": Array(p.found), "won_ever": p.won_ever, "best_cents": p.best_cents}
	_save()


func load_progress() -> Progress:
	var d: Dictionary = _data.progress
	var p := Progress.new()
	for t: int in d.found:
		if t >= 1 and t <= Pieces.COUNT and t not in p.found:
			p.found.append(t)
	p.found.sort()
	p.won_ever = d.won_ever
	p.best_cents = d.best_cents
	return p


## The saved settings, with defaults for any key an older save lacks.
func settings() -> Dictionary:
	var s := DEFAULT_SETTINGS.duplicate()
	s.merge(_data.settings, true)
	return s


func set_setting(key: String, value: Variant) -> void:
	_data.settings[key] = value
	_save()


## Starting another game would throw this one away: ask first, unless it's over or nothing scored.
static func needs_confirm_to_discard(s: GameState) -> bool:
	return not s.over and s.score_cents > 0


func _save() -> void:
	var err := _store.save_data(_data)
	if err != OK:
		push_warning("Moneditas: could not save (%s)" % error_string(err))

## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

const GROWTH := 2  # cells added per ember eaten
const SCORE_PER_EMBER := 1

var board: Board
var dragon: Dragon
var ember := Vector2i.ZERO
var has_ember := false
var score := 0
var rng := RandomNumberGenerator.new()
var started := false
var over := false


func _init(grid_size: Vector2i, seed_value := 121) -> void:
	rng.seed = seed_value
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	_place_ember()


## player's first turn also starts the run
func turn(direction: Vector2i) -> void:
	started = true
	dragon.turn(direction)


## One step of the rules: move, then crash or eat. The tail has already moved when the
## head is checked, so entering the cell the tail just left is safe.
func tick() -> void:
	if not started or over:
		return
	dragon.tick()
	var head := dragon.body[0]
	if board.is_solid(head) or head in dragon.body.slice(1):
		over = true
		return
	if has_ember and head == ember:
		score += SCORE_PER_EMBER
		dragon.grow(GROWTH)
		_place_ember()


## Put the ember on a random open cell. Not solid and not under the dragon
func _place_ember() -> void:
	var open_cells: Array[Vector2i] = []
	for cell: Vector2i in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body:
			open_cells.append(cell)
	has_ember = not open_cells.is_empty()
	if has_ember:
		ember = open_cells[rng.randi_range(0, open_cells.size() - 1)]

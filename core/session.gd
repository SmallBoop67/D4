## One run at the game: the board and the dragons on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

const GROWTH := 2  # cells added per ember eaten
const SCORE_PER_EMBER := 1
const EMBER_COUNT := 3

var board: Board
var dragon: Dragon  # the player's
var dragons: Array[Dragon] = []  # the player first, then the rival if there is one
var controllers: Array[Controller] = []  # same order as dragons; null = driven by input
var embers: Array[Vector2i] = []
var score := 0
var rng := RandomNumberGenerator.new()
var started := false
var over := false


func _init(grid_size: Vector2i, seed_value := 121, rival: Controller = null) -> void:
	rng.seed = seed_value
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	dragons.append(dragon)
	controllers.append(null)
	if rival != null:
		@warning_ignore("integer_division")
		var start := Vector2i(grid_size.x / 2, grid_size.y * 3 / 4)
		dragons.append(Dragon.new(grid_size, 4, start, Vector2i.LEFT))
		controllers.append(rival)
	_fill_embers()


## player's first turn also starts the run
func turn(direction: Vector2i) -> void:
	started = true
	dragon.turn(direction)


## The other living dragon. Controllers use this to look around.
func opponent(of: Dragon) -> Dragon:
	for d in dragons:
		if d != of and d.alive:
			return d
	return null


func crashes(_dragon: Dragon, cell: Vector2i) -> bool:
	return not is_open(cell)


func is_open(cell: Vector2i) -> bool:
	if board.is_solid(cell):
		return false
	for d in dragons:
		if d.alive and cell in d.body:
			return false
	return true


## One step of the rules. Everyone steers from the same world, everyone moves, then
## collisions are judged together so neither dragon gets an advantage from going first.
## The tail has already moved when heads are checked, so entering the cell a tail
## just left is safe.
func tick() -> void:
	if not started or over:
		return
	for i in dragons.size():
		if controllers[i] != null and dragons[i].alive:
			controllers[i].steer(self, dragons[i])
	for d in dragons:
		if d.alive:
			d.tick()
	_resolve()
	if not dragon.alive:
		over = true
		return
	for d in dragons:
		if d.alive and d.body[0] in embers:
			embers.erase(d.body[0])
			if d == dragon:
				score += SCORE_PER_EMBER
			d.grow(GROWTH)
	_fill_embers()


## Decide who crashed on the post-move world, then apply all deaths at once.
func _resolve() -> void:
	var doomed: Array[Dragon] = []
	for d in dragons:
		if not d.alive:
			continue
		var head := d.body[0]
		if board.is_solid(head) or head in d.body.slice(1):
			doomed.append(d)
			continue
		for o in dragons:
			if o == d or not o.alive:
				continue
			if head in o.body.slice(1):
				doomed.append(d)  # ran into the other's body
			elif head == o.body[0] and d.body.size() <= o.body.size():
				doomed.append(d)  # head-on: the shorter dies, a tie kills both
	for d in doomed:
		d.alive = false


## Put the ember on a random open cell. Not solid and not under any living dragon
func _fill_embers() -> void:
	var open_cells: Array[Vector2i] = []
	for cell: Vector2i in board.tiles:
		if not board.is_solid(cell) and not _under_a_dragon(cell) and cell not in embers:
			open_cells.append(cell)
	while embers.size() < EMBER_COUNT and not open_cells.is_empty():
		var pick := rng.randi_range(0, open_cells.size() - 1)
		embers.append(open_cells[pick])
		open_cells.remove_at(pick)


func _under_a_dragon(cell: Vector2i) -> bool:
	for d in dragons:
		if d.alive and cell in d.body:
			return true
	return false

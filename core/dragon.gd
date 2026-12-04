## The dragon's rules on the grid: no Nodes, no engine callbacks, testable headless.
class_name Dragon
extends RefCounted

const MAX_QUEUED_TURNS := 2

var size: Vector2i
var body: Array[Vector2i] = []  # head first
var heading := Vector2i.RIGHT
var alive := true
var _turns: Array[Vector2i] = []  # turns wait here until the next tick (Command)
var _pending_growth := 0


func _init(
	grid_size: Vector2i, length := 4, start := Vector2i(-1, -1), facing := Vector2i.RIGHT
) -> void:
	size = grid_size
	heading = facing
	if start == Vector2i(-1, -1):
		@warning_ignore("integer_division")  # the middle cell, rounded down, on purpose
		start = grid_size / 2
	for i in length:
		body.append(start - heading * i)


## Queue a turn. Ignored if it would reverse into the neck or repeat the last turn,
## so two quick key presses within one tick still behave.
func turn(direction: Vector2i) -> void:
	var last: Vector2i = heading if _turns.is_empty() else _turns.back()
	if direction == last or direction == -last or _turns.size() >= MAX_QUEUED_TURNS:
		return
	_turns.append(direction)


## Advance one cell, taking the next queued turn first. The dragon doesn't know about
## walls or its own body: Session checks the new head after this move.
func tick() -> void:
	if not _turns.is_empty():
		heading = _turns.pop_front()
	body.push_front(body[0] + heading)
	if _pending_growth > 0:
		_pending_growth -= 1
	else:
		body.pop_back()


func grow(amount: int) -> void:
	_pending_growth += amount

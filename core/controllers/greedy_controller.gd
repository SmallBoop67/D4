class_name GreedyController
extends Controller

const TRAPPED := -1000  # a move into a pocket too small for the body
const RISKY := -500  # a move the other dragon's head could also take


func steer(session: Session, dragon: Dragon) -> void:
	var best := dragon.heading
	var best_score := -INF
	var other := session.opponent(dragon)
	# Straight first: on a tie it keeps going, which looks calmer than zig-zagging.
	for direction in [
		dragon.heading, Kit.quarter_turn(dragon.heading), -Kit.quarter_turn(dragon.heading)
	]:
		var cell: Vector2i = dragon.body[0] + direction
		if session.crashes(dragon, cell):
			continue
		var score := 0.0
		if not session.embers.is_empty():
			score = -float(_nearest(cell, session.embers))
		var room := _room(session, cell, dragon.body.size())
		if room < dragon.body.size():
			score += TRAPPED + room  # if every way is a trap, pick the roomiest
		if other != null and other.body.size() >= dragon.body.size():
			if _distance(cell, other.body[0]) == 1:
				score += RISKY
		if score > best_score:
			best_score = score
			best = direction
	if best != dragon.heading:
		dragon.turn(best)


## How many cells are open from here, counting up to enough. Both bodies count as
## walls, which is cautious: tails move away, but not before the head gets there.
func _room(session: Session, from: Vector2i, enough: int) -> int:
	var seen := {from: true}
	var frontier: Array[Vector2i] = [from]
	while not frontier.is_empty() and seen.size() < enough:
		var cell: Vector2i = frontier.pop_back()
		for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = cell + step
			if not seen.has(next) and session.is_open(next):
				seen[next] = true
				frontier.append(next)
	return seen.size()


## the rival chases whichever one it can reach first
func _nearest(from: Vector2i, cells: Array[Vector2i]) -> int:
	var best: int = 1 << 30
	for cell in cells:
		best = mini(best, _distance(from, cell))
	return best


func _distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

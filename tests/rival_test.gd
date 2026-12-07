extends "res://tests/test_case.gd"


const SIZE := Vector2i(20, 20)


## A started session with a rival, no embers, and the rival's AI switched off so the tests exercise the collision rules.
func _session() -> Session:
	var s := Session.new(SIZE, 1, GreedyController.new())
	s.started = true
	s.embers.clear()
	s.controllers[1] = null
	return s


## Put a dragon on exact cells (head first) facing a direction.
func _place(d: Dragon, cells: Array, facing: Vector2i) -> void:
	d.body.assign(cells)
	d.heading = facing


func _line(head: Vector2i, facing: Vector2i, length: int) -> Array:
	var cells := []
	for i in length:
		cells.append(head - facing * i)
	return cells


func test_equal_head_on_kills_both() -> void:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(5, 5), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(7, 5), Vector2i.LEFT, 4), Vector2i.LEFT)
	s.tick()
	assert_true(not s.dragons[0].alive)
	assert_true(not s.dragons[1].alive)
	assert_true(s.over)


func test_longer_dragon_wins_head_on() -> void:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(5, 5), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(7, 5), Vector2i.LEFT, 5), Vector2i.LEFT)
	s.tick()
	assert_true(not s.dragons[0].alive)
	assert_true(s.dragons[1].alive)


func test_head_swap_kills_both() -> void:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(5, 5), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(6, 5), Vector2i.LEFT, 4), Vector2i.LEFT)
	s.tick()
	assert_true(not s.dragons[0].alive)
	assert_true(not s.dragons[1].alive)


## `mover` drives its head into the side of the other dragon's body.
func _run_into_body(mover: int) -> Session:
	var s := _session()
	var other := 1 - mover
	_place(s.dragons[mover], _line(Vector2i(5, 5), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	# A vertical dragon moving down, with (6, 5) in the middle of its body after the move.
	_place(s.dragons[other], _line(Vector2i(6, 8), Vector2i.DOWN, 6), Vector2i.DOWN)
	s.tick()
	return s


func test_running_into_a_body_kills_only_the_mover() -> void:
	var s := _run_into_body(0)
	assert_true(not s.dragons[0].alive)
	assert_true(s.dragons[1].alive)


func test_body_collision_is_the_same_for_either_dragon() -> void:
	var a := _run_into_body(0)
	var b := _run_into_body(1)
	assert_eq(a.dragons[0].alive, b.dragons[1].alive)
	assert_eq(a.dragons[1].alive, b.dragons[0].alive)


## The other dragon's tail is on (6, 5) and moves away as the mover arrives.
func _into_vacated_tail(other_grows: bool) -> Session:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(5, 5), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(6, 8), Vector2i.DOWN, 4), Vector2i.DOWN)
	if other_grows:
		s.dragons[1].grow(1)
	s.tick()
	return s


func test_entering_a_cell_the_tail_just_left_is_safe() -> void:
	var s := _into_vacated_tail(false)
	assert_true(s.dragons[0].alive)
	assert_true(s.dragons[1].alive)


func test_a_growing_tail_stays_solid() -> void:
	var s := _into_vacated_tail(true)
	assert_true(not s.dragons[0].alive)
	assert_true(s.dragons[1].alive)


func test_player_death_ends_the_run() -> void:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(18, 10), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(10, 15), Vector2i.LEFT, 4), Vector2i.LEFT)
	s.tick()
	assert_true(not s.dragons[0].alive)
	assert_true(s.over)


func test_rival_death_does_not_end_the_run() -> void:
	var s := _session()
	_place(s.dragons[0], _line(Vector2i(10, 10), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	_place(s.dragons[1], _line(Vector2i(18, 15), Vector2i.RIGHT, 4), Vector2i.RIGHT)
	s.tick()
	assert_true(not s.dragons[1].alive)
	assert_true(s.dragons[0].alive)
	assert_true(not s.over)
    
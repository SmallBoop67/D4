extends "res://tests/test_case.gd"


func _start(session: Session) -> void:
	session.turn(session.dragon.heading)


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	_start(session)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func _feed(session: Session) -> void:
	_start(session)
	session.ember = session.dragon.body[0] + session.dragon.heading
	session.has_ember = true


func test_eating_grows_the_body_by_growth() -> void:
	var session := Session.new(Vector2i(10, 10))
	var start := session.dragon.body.size()
	_feed(session)
	session.tick()
	assert_eq(session.dragon.body.size(), start)
	session.ember = Vector2i(1, 1)
	for i in Session.GROWTH:
		session.tick()
	assert_eq(session.dragon.body.size(), start + Session.GROWTH)


func test_score_counts_embers_eaten() -> void:
	var session := Session.new(Vector2i(10, 10))
	_feed(session)
	session.tick()
	_feed(session)
	session.tick()
	assert_eq(session.score, 2)


func test_a_new_ember_never_lands_on_the_dragon_or_a_wall() -> void:
	for seed_value in 200:
		var session := Session.new(Vector2i(6, 6), seed_value)
		_feed(session)
		session.tick()
		assert_true(session.ember not in session.dragon.body)
		assert_true(not session.board.is_solid(session.ember))


func _ember_sequence(seed_value: int) -> Array[Vector2i]:
	var session := Session.new(Vector2i(10, 10), seed_value)
	var seen: Array[Vector2i] = [session.ember]
	for i in 3:
		_feed(session)
		session.tick()
		seen.append(session.ember)
	return seen


func test_same_seed_places_the_same_embers() -> void:
	assert_eq(_ember_sequence(7), _ember_sequence(7))


func test_the_seed_changes_where_embers_go() -> void:
	assert_true(_ember_sequence(7) != _ember_sequence(8))


func test_nothing_moves_until_the_first_turn() -> void:
	var session := Session.new(Vector2i(10, 10))
	var before := session.dragon.body.duplicate()
	for i in 3:
		session.tick()
	assert_eq(session.dragon.body, before)
	_start(session)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_hitting_a_wall_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.has_ember = false
	_start(session)
	for i in 3:
		session.tick()
	assert_true(not session.over)
	session.tick()
	assert_true(session.over)


func _loop_back(session: Session) -> void:
	session.has_ember = false
	for direction in [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN]:
		session.turn(direction)
		session.tick()


func test_biting_the_body_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon = Dragon.new(Vector2i(10, 10), 5)
	_loop_back(session)
	assert_true(session.over)


func test_chasing_the_tail_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	_loop_back(session)
	assert_true(not session.over)

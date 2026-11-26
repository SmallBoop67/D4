extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func _feed(session: Session) -> void:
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

## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(24, 24)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID, randi(), GreedyController.new())
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segment_pools: Array = []  # one array of MeshInstance3D per dragon
var camera := Camera3D.new()
var ember_pool: Array[MeshInstance3D] = []
var minimap := Minimap.new()
var score_label := Label.new()
var message := Label.new()
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	_build_stage()
	_build_hud()
	_draw_all()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if session.over:
		if _is_space(event):
			_restart()
		return
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.turn(DIRECTIONS[action])


func _is_space(event: InputEvent) -> bool:
	return (
		event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE
	)


func _restart() -> void:
	session = Session.new(GRID, randi(), GreedyController.new())
	_clock = 0.0
	_draw_all()


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS
		session.tick()
		_draw_all()
	_follow(delta)
	for ember in ember_pool:
		ember.rotation.y += delta * 1.5


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	while segment_pools.size() < session.dragons.size():
		segment_pools.append([])
	for i in session.dragons.size():
		_draw_one(session.dragons[i], segment_pools[i], i)


func _draw_one(dragon: Dragon, segments: Array, index: int) -> void:
	var body := dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment: MeshInstance3D = segments[i]
		# A dead rival disappears; the player's dragon stays where it crashed, as before.
		segment.visible = i < body.size() and (dragon.alive or index == 0)
		if not segment.visible:
			continue
		var cell := body[i]
		var piece_name = Kit.Piece.keys()[placed[i][0]].to_lower()
		if index > 0:
			piece_name = "rival_" + piece_name
		segment.mesh = meshes[piece_name]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2



func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	score_label.position = Vector2(16, 12)
	score_label.add_theme_font_size_override("font_size", 32)
	hud.add_child(score_label)
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size", 40)
	hud.add_child(message)
	add_child(hud)

	minimap.show_session(session)
	hud.add_child(minimap)
	minimap.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_KEEP_SIZE, 16
	)


func _draw_embers() -> void:
	while ember_pool.size() < session.embers.size():
		var ember := MeshInstance3D.new()
		ember.mesh = meshes["ember"]
		add_child(ember)
		ember_pool.append(ember)
	for i in ember_pool.size():
		ember_pool[i].visible = i < session.embers.size()
		if ember_pool[i].visible:
			ember_pool[i].position = _center(session.embers[i])


func _draw_score() -> void:
	score_label.text = "Embers: %d" % session.score


func _draw_message() -> void:
	message.visible = not session.started or session.over
	if session.over:
		message.text = (
			"The Dragon's flame went out with %d embers\nSpace to try again" % session.score
		)
	else:
		message.text = "Press an arrow key to turn"


func _draw_all() -> void:
	_draw_dragon()
	_draw_embers()
	_draw_score()
	_draw_message()

	minimap.show_session(session)

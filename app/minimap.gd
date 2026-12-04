## A top-down map of the board; reads the session

class_name Minimap
extends Control

const CELL_PX := 3
const TILE_COLORS := {"floor": Color("2b2522"), "wall": Color("0e0b10")}

const UNKNOWN_TILE := Color.MAGENTA
const EMBER := Color("ffb347")
const PLAYER := Color("e8542a")
const RIVAL := Color("c2361b")
const FRAME := Color(1, 1, 1, 0.6)

var session: Session = null


func show_session(s: Session) -> void:
	session = s
	size = Vector2(s.board.size * CELL_PX)
	queue_redraw()


func _draw() -> void:
	if session == null:
		return
	_paint_tiles()
	_paint_ember()
	_paint_dragons()
	draw_rect(Rect2(Vector2.ZERO, size), FRAME, false)


## map square covering grid cell
func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell * CELL_PX), Vector2.ONE * CELL_PX)


## paints board tiles in matching color
func _paint_tiles() -> void:
	var tiles: Dictionary = session.board.tiles
	for cell in tiles:
		draw_rect(_cell_rect(cell), TILE_COLORS.get(tiles[cell], UNKNOWN_TILE))


## paints / accentuates the ember
func _paint_ember() -> void:
	if session.has_ember:
		draw_rect(_cell_rect(session.ember).grow(1), EMBER)


## paints the dragon
func _paint_dragons() -> void:
	for i in session.dragons.size():
		var dragon = session.dragons[i]
		if not (dragon.alive or i == 0) or dragon.body.is_empty():
			continue
		var color: Color = PLAYER if i == 0 else RIVAL
		for cell in dragon.body:
			draw_rect(_cell_rect(cell), color)
		draw_rect(_cell_rect(dragon.body[0]), color.lightened(0.4))

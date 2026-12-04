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

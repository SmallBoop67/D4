## Decides which way a dragon should face this tick. A controller only ever calls
## dragon.turn(); it never moves the dragon or changes the session. That keeps the
## rules in Session, so every dragon obeys the same ones.
class_name Controller
extends RefCounted


func steer(_session: Session, _dragon: Dragon) -> void:
	pass

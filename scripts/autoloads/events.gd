extends Node
## Global signal-only event bus (Autoload). Systems emit and listen here
## without holding direct references to each other.

signal civilian_registered(civilian: Node)
signal civilian_downed(civilian: Node)
signal target_hit(target: Node, damage: int, direction: Vector2)
signal snowball_missed
signal combo_changed(streak: int, ratio: float)
signal combo_full
signal snow_fever_changed(active: bool)
signal hit_feel_requested(hit_stop: float, shake_strength: float)
signal ultimate_used

var snow_fever_active: bool = false
var combo_is_full: bool = false

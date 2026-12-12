class_name CardTextSet
extends Resource
## The explanation texts of all cards in one language. Make one .tres per
## language (en, tr...) and list them on the card choice screen.

## Language code this set is for, e.g. "en" or "tr".
@export var locale: String = "en"
@export var more_ammo: String = "22"
@export var move_speed: String = "22"
@export var ball_speed: String = "22"


func text_for(buff: CardData.Buff) -> String:
	match buff:
		CardData.Buff.MORE_AMMO:
			return more_ammo
		CardData.Buff.MOVE_SPEED:
			return move_speed
	return ball_speed

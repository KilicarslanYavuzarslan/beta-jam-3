class_name CardData
extends Resource
## One upgrade card: its picture and the buff it gives when picked.

enum Buff { MORE_AMMO, MOVE_SPEED, BALL_SPEED }

@export var picture: Texture2D
@export var buff: Buff = Buff.MORE_AMMO
## MORE_AMMO: extra tray slots. MOVE_SPEED / BALL_SPEED: added to the
## multiplier (0.25 = 25% faster).
@export var amount: float = 1.0

extends Node
## Global signal-only event bus (Autoload). Systems emit and listen here
## without holding references to each other. No state lives here: whoever
## owns a fact (ComboManager, LevelProgress...) keeps it and announces changes.

# --- Hits and combo ---
## A hurtbox that counts for the combo was hit (see Hurtbox.reports_hits).
signal target_hit(target: Node, damage: int, direction: Vector2)
## A thrown snowball landed or hit a wall without hitting a target.
signal snowball_missed
## Combo bar fill, 0..1.
signal combo_bar_changed(ratio: float)
## The bar just reached full: the ultimate can be cast.
signal combo_full
## Consecutive-hit counter (resets on a miss or timeout).
signal streak_changed(streak: int)
signal snow_fever_changed(active: bool)
## Placeholder hook for the music layer (M6): 1.0 is normal speed.
signal music_speed_changed(speed: float)
## The ultimate landed and did its damage; the bar should empty.
signal ultimate_used

# --- Level progress ---
signal civilian_downed(civilian: Node)
## A civilian ran away in panic and left the level (counts like a downed one for progress).
signal civilian_escaped(civilian: Node)
## A snowball hit something or landed here; civilians within earshot panic.
signal snowball_noise(at: Vector2)
## Civilians still standing (not counting Leo).
signal remaining_changed(remaining: int)
signal level_cleared
## The little sister at the end of the street was hit: the game is over.
signal sister_killed

# --- Cards ---
## The last police fighter is down: the card choice appears.
signal police_cleared(group: Node)
## The player stands at a closed police gate ("defeat everyone" hint on/off).
signal gate_warning_changed(active: bool)
signal fighter_downed(fighter: Node)
## The player picked a card; whoever it buffs applies it.
signal card_picked(card: CardData)

# --- Player health ---
signal player_health_changed(current: int, maximum: int)
## Player health reached zero: the death screen takes over.
signal player_died

class_name FighterStats
extends Resource
## Tunable numbers for a Fighter. Data only: runtime state lives on the
## Fighter node, never in this Resource.

@export_group("Health and hits")
## Tap throws do 1 damage, charged throws 2: five taps or three charged hits.
@export var max_health: int = 5
## Seconds a hit fighter is frozen before it acts again.
@export var stun_duration: float = 0.4
## Hits of at least this damage (charged throw, ultimate) also knock back.
@export var heavy_hit_damage_threshold: int = 2
@export var knockback_speed: float = 150.0
@export var knockback_damping: float = 950.0

@export_group("Movement")
@export var wander_speed: float = 30.0
@export var chase_speed: float = 92.0
@export var acceleration: float = 420.0
@export var deceleration: float = 600.0

@export_group("Awareness")
## The player closer than this makes a fighter start chasing. Keep it smaller than
## the wake-up rect of the Fighter scene's OffscreenSleeper.
@export var sight_range: float = 360.0
## A chasing fighter gives up once the player is farther than this.
@export var give_up_distance: float = 440.0
## A chasing fighter stops this close to the player.
@export var stop_distance: float = 110.0
## Seconds between path updates while chasing (the path is not recomputed every frame).
@export var path_refresh_interval: float = 0.25

@export_group("Timers")
@export var idle_duration_min: float = 0.8
@export var idle_duration_max: float = 2.0
@export var wander_duration_min: float = 1.0
@export var wander_duration_max: float = 2.4

@export_group("Attack")
## A fighter within this distance starts a throw (when its cooldown is ready).
@export var attack_range: float = 360.0
## Seconds the fighter stands still, snowball raised, before it throws.
## A hit during the wind-up cancels the throw.
@export var windup_duration: float = 0.6
## Seconds after a throw before the next wind-up may start.
@export var attack_cooldown: float = 1.0
## Snowball height above the feet (chest height, same as the player's throw).
@export var throw_height: float = 16.0
## Flight and damage of the fighter's snowball.
@export var throw_stats: SnowballStats

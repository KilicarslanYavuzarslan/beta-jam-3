# HANDOFF M2 -> M3

M2 was built by a teammate, then reviewed and brought up to the coding standards in this thread (see `REVIEW_M2_teammate_copy.md` for the review of the original copy). TASKS.md checkboxes are not ticked: that file is Saroz's.

## State of each M2 section
- **2.1 Civilian:** done. States Idle / Wander / Flee / Stunned / Down. Health 2 (`CivilianStats.max_health`): a tap (1 damage) stuns, a second tap downs. A hit of 2+ damage (charged throw, ultimate) also knocks back, and a downed civilian still slides before lying down. The player is detected with `SightArea` (starts fleeing) and `SafeArea` (calms down), so `Civilian.tscn` runs alone.
- **2.2 Event bus + counter:** done. `Events` is signals only. `LevelProgress` counts the `civilians` group and emits `remaining_changed` and `level_cleared`.
- **2.3 Combo bar:** done. `ComboManager` (Timers and one Tween, no `_process`). Each hit fills 0.34 of the bar (three hits = full, `combo_full`), the bar drains after 3 s. Numbers in `ComboStats.tres`.
- **2.4 Snow Fever:** done. 5 hits in a row (3 s between hits, a miss resets it). 6 s, +35% player speed (`PlayerStats`), confetti on both screen edges, `music_speed_changed` signal for M6. Misses do not break a running fever.
- **2.5 Ultimate:** done. Right click with a full bar (`ultimate` input action now in `project.godot`). Giant snowball to the cursor, circle blast on landing, bar emptied after the blast. Data in `UltimateStats.tres`.
- **2.6 Hit feedback:** done. `GameFeel.tres` holds hit-stop, shake and flash values.
- **Level-clear loop (extra):** when the last civilian falls, `LevelClearScreen` shows "SAHA TEMİZ!" after 1 s with a restart button.

## Changes made to the teammate's code
- `Events`: removed state variables and the unused `civilian_registered` and `hit_feel_requested` signals; signals renamed for clarity (`combo_bar_changed`, `streak_changed`).
- `Hurtbox`: new `reports_hits` flag; hits on targets now reach the combo from one place instead of per target type. Fighters in M3 only need `reports_hits = true`.
- `Snowball`: comments restored, `landed` signal and `reports_miss` flag added.
- `Player.tscn`: now in group `player`, has the `Ultimate` node. `player.gd` reads the fever speed from `PlayerStats`.
- `the_level.tscn`: rebuilt with 15 civilians (the M4 count), floor back at y -100..100, HUD as small scenes.
- HUD pieces are now scenes (`RemainingCounter`, `ComboBar`, `SnowFeverConfetti`, `LevelClearScreen`) instead of nodes built in code.

## Balance after play-testing (Saroz confirmed "it works for now")
- Snowballs: tap 560 px/s, range 300; charged 440 px/s, range 340; ultimate ball 540 px/s, range 280. Civilians flee at 82 px/s, player runs at 120 px/s.

## Collision layers now in use
1 player, 2 civilian (hurtboxes), 3 fighter, 4 player_projectile, 5 enemy_projectile, 6 world, 7 npc_barrier (civilians only, keeps them off the top wall), 8 player_barrier (player only, stops feet at y -78). Civilian bodies are on no layer (only their hurtbox is).

## How to test
F5. Hit civilians with taps and charged throws (stun, knockback, down). Land three hits in a row to see the bar fill, right click for the ultimate. Five quick hits start Snow Fever. Down all 15 for the level-clear screen.
Checked headless: stun, down, knockback slide, bar, fever start and end, ultimate blast (hits near the landing point, misses far ones), level-clear signal. Not checked by eye: HUD layout and how it feels.

## Open items
- Deleted the two obsolete M2 builder scripts in `tools/` (Saroz agreed). The M1 one-shots were deleted too, so `tools/` is gone.
- M1 items 1.8 and 1.9 still need Saroz's confirmation by playing.
- `TargetDummy` is no longer in the level (kept as a scene).
- Civilians are never processed off-screen yet (M3 3.4).
- Tuning values (hit counts, stun time, health) are first guesses.
- Street layout is still the 2400 px test strip. Open questions from `CHANGE_street_map.md` (walk back left? strip height 270 or 360?) block the real map in M4.
- `TASKS.md` is not updated: tick M2, apply the street-map edits and note decisions (Saroz's OK needed).
- For M3: fighter hurtboxes need `reports_hits = true`; enemy snowballs use layer 5 (`enemy_projectile`) and must not call `Events.snowball_missed` (set `reports_miss = false`). Civilian state machine and `SightArea` pattern can be reused. Player has no `Health` yet; `PlayerBarrierTop` and ball height (16 px above the feet) matter for enemy throws too.

## Git
Repository exists (GitHub Desktop). `.godot/` is ignored; commit `.uid` and `.import` files. Teammates: clone, pull before working, commit and push after. Do not copy the folder over via USB.

## Bug fix: civilians at the top wall could not be hit
- Cause 1: a civilian's feet could reach y -94, so most of its 32 px body (hurtbox) was inside the top building's collision. A ball touching the wall and the hurtbox in the same step got the wall signal first and was removed.
- Cause 2: the civilian's own body was on the same layer as its hurtbox, so the ball could also be "stopped" by the civilian body.
- Cause 3: a ball that ended its flight exactly on a target was freed before the hit was reported.
- Fix: invisible `CivilianBarrierTop` (layer 7 `npc_barrier`, only civilians collide with it) keeps civilians' bodies fully inside the street; civilian bodies are no longer on the projectile layer; walls stop the ball one step later so hits win; the ball waits two physics frames at the end of its flight.
- Player at the top wall: balls fly at chest height (16 px above the feet), so a player standing in the top ~10 px threw from inside the wall. Fixed with an invisible `PlayerBarrierTop` (layer 8 `player_barrier`, only the player collides) that stops the player at feet y -78. The street is 22 px shallower at the top for the player.

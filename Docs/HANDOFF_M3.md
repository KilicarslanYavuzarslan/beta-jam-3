# HANDOFF M3 -> M4

M3 (fighters and death) is done and play-tested by Saroz ("it works"). Extras added in the same thread: NPC sprites, sounds, health bar art, main menu. TASKS.md checkboxes are not ticked: that file is Saroz's.

## State of each M3 section
- **3.1 Fighter:** `scenes/Fighter.tscn`, `scripts/targets/fighter.gd`, `FighterStats.tres`. States Idle / Wander / Chase / Attack / Stunned / Down. Spots the player with `SightArea`, gives up when the player leaves `GiveUpArea` (stale-target safe, see 3.4). Chase uses `NavigationAgent2D`; the path is refreshed by `PathTimer` every 0.25 s. Health 5 (tap 1, charged 2). Does not count for `LevelProgress` (only the `civilians` group does). Down is permanent.
- **Navigation:** `resources/navigation/StreetNavigation.tres` (baked once by a throw-away script, not in the project): the street y -60..92, x 8..2392 with a hole around each crate. Node `StreetNavigation` in `the_level.tscn`. The 2400 px test street only: M4 replaces it with the real map polygon.
- **3.2 Fighter attack:** wind-up (0.6 s, body tints red, red square over the head), then a snowball from chest height (16 px above the feet) aimed at the player's chest. A hit during the wind-up cancels the throw (stun). `scenes/EnemySnowball.tscn` inherits `Snowball.tscn` (layer 5, mask player hurtbox + world, `reports_miss = false`, red ball). Data: `EnemySnowballStats.tres`. `snowball.gd` was not touched.
- **3.3 Player health and death:** `PlayerHealth` node (with `Health` and `InvulnerableTimer`) on `Player.tscn`; player `Hurtbox` on layer 9. 5 HP, 1.0 s invulnerability with blink after a hit, whole dash invulnerable + 0.1 s after (`dash_grants_iframes` switch). While invulnerable the hurtbox is not monitorable, so balls fly through. Death: tree pauses, fade to black, "KAYBETTİN" screen with a restart button (`DeathScreen`). Data: `PlayerHealthStats.tres`.
- **3.4 Off-screen processing:** `OffscreenSleeper` (a `VisibleOnScreenNotifier2D` scene) as a child of `Civilian.tscn` and `Fighter.tscn`. When it leaves the view it sets the target's `process_mode` to Disabled (physics, timers, tweens stop). Starts asleep. Wake-up rect: civilians 192x160, fighters 600x400. Level now has 15 civilians + 10 fighters. Confirmed working by Saroz.

## Tuned values (play-test feedback)
- Player snowballs: tap 700 px/s, range 360; charged 550 px/s, range 400 (range only matters if the cursor is farther than that; the screen shows about 240 px sideways).
- Fighters: sight 360, give-up 440, stop distance 110, attack range 360, wind-up 0.6 s, cooldown 1.0 s. Enemy ball 300 px/s, range 460, damage 1.
- Civilians flee at 100 px/s (was 82). Player runs 120 px/s (162 in Snow Fever).

## Collision layers now in use
1 player, 2 civilian hurtbox, 3 fighter hurtbox, 4 player_projectile, 5 enemy_projectile, 6 world, 7 npc_barrier, 8 player_barrier, **9 player_hurtbox (new)**. Layers 8 and 9 have no name in `project.godot` yet (cosmetic).

## Non-obvious things
- A **disabled node does not hear its areas**. A fighter's `give_up_distance` (440) must stay smaller than its wake-up rect reach (about 540 px sideways) so it never sleeps mid-chase with a stale `_target`.
- Fighters can shoot from outside the screen (attack range 360 > 240 px half view). Saroz asked for this; revisit if it feels unfair.
- Death uses `get_tree().paused = true`; `DeathScreen` has process mode Always. Reload only on the button.
- Headless Godot cannot test the off-screen notifier (no renderer): all targets stay asleep there.
- `Events` got two signals: `player_health_changed(current, maximum)` and `player_died`.
- `CharacterAnimator` uses a 0.05 s Timer, not per-frame code. The old coloured `Body` and `SnowAngelMark` ColorRects are kept fully transparent so `civilian.gd` / `fighter.gd` flash and hide logic still work; the sprites are their children.

## Art and sound placed (all from `Art/`)
- **NPC sprites** (`npc.png`, 57x86): top row = facing right, middle row = facing left (my reading; swap two names in `NpcFrames.tres` if wrong), bottom = lying. Civilians, fighters (orange tint) and the player (untinted) all use it. Frames padded to 32x32 with feet at the bottom centre.
- **Sounds** (chosen by file name; Saroz to listen): small and big throw, empty tray, reload, dash, hit (`alternatif kar topu sesi`, a guess), civilian down (`ıyy sesi`, a guess), Snow Fever start, fighter throw (positional). They live in `Player.tscn > Sfx` (swap streams in the Inspector) and `Fighter.tscn > ThrowSound`.
- **UI:** health bar art (red below 40%), snowball icon in the ammo tray, main menu with snowball buttons (START, CREDITS, EXIT; hover tint and grow, press shrink). Title "SNOWBALL DECEPTION". Game starts on `scenes/ui/MainMenu.tscn` (`run/main_scene` changed, with Saroz's OK).
- **Snow Fever particles** are white snowflakes now.
- **Not placed:** map/buildings/trees/bench/bush (M4), bounce/lemonade/siren/gun/lullaby/flashback/heartbeat/psych-room sounds (M4 to M6), `büyük kar topu yaparken.m4a` (Godot cannot import m4a: convert to ogg/wav), music (unclear which file is game music: `ara yüz sesi.mp3`, 107 s, might be the main loop; ask Saroz).

## Open items
- `TASKS.md` is not updated: tick M2 and M3, note decisions (Saroz's OK needed).
- Map art files are 480x272 each (exactly one screen); `map boş`, `binalar`, `polisli bina`. Street layout questions from `CHANGE_street_map.md` still block the real map (walk back left? strip height 270 or 360?).
- Fighter facing while winding up follows the last walking direction, not the player.
- Credits panel is a placeholder (real names missing). Lost and level-clear screens have no "back to menu" button.
- Project name in `project.godot` is still "betaJam3"; GDD working title still "Snowball Redemption".
- Teammates were given the repo (GitHub Desktop); no push from them yet, so the git workflow is untested.
- Art folders have long names (`Karakterler-2026...`); rename inside Godot's FileSystem dock only.

## How to test
F5 opens the menu. BAŞLA starts the level. Get hit by fighters (HP squares/bar bottom-left), dash through balls, die and restart. Hit fighters during their wind-up. Walk the whole street and check that far targets are Disabled in the Remote tab.

## Git
Saroz commits with GitHub Desktop; commit after each confirmed section. `.godot/` ignored; commit `.uid` and `.import` files.

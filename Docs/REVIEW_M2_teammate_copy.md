# Review of the teammate's M2 copy (vs the M1 baseline)

Checked 2026-12-12. Baseline = last state built in the M1 thread (file list and sizes) plus the plan in `TASKS.md`. The project opens and runs 60 frames headless in Godot 4.7.2 with no script errors. I did not play it, so behavior notes come from reading the code.

## Verdict
M2 is roughly 60% done. Civilians, the counter, the combo bar, Snow Fever, hit-stop and shake exist and are wired. **The Ultimate (2.5) is written but never attached, so right-click does nothing.** Stun and knockback (2.1) can never trigger. There is no level-clear/win ending, and the docs were not updated (no checkboxes ticked, no `HANDOFF_M2.md`).

## 1. What changed vs M1

**New scripts**
- `autoloads/events.gd`: the `Events` autoload (registered in `project.godot`).
- `targets/civilian.gd` + `scenes/Civilian.tscn` + `resources/stats/civilian_stats.tres`: civilian with Idle / Wander / Flee / Down.
- `systems/combo_manager.gd`: streak, decay, Snow Fever timer.
- `systems/hit_feel_manager.gd` + `resources/game_feel.gd` + `default_game_feel.tres`: hit-stop and camera shake.
- `player/player_ultimate.gd`: right-click giant snowball with AoE (**not in any scene**).
- `ui/remaining_counter.gd`, `ui/combo_bar.gd`, `ui/snow_fever_confetti.gd`: HUD pieces.
- `tools/build_m2_2_1_civilian.gd`, `tools/build_m2_2_2_counter.gd`: one-shot builders, still there.

**Modified**
- `player.gd`: new `snow_fever_speed_multiplier` (1.35); listens to `Events.snow_fever_changed`; charge slow and fever speed are now two separate multipliers. Clean change.
- `snowball.gd`: now emits `Events.snowball_missed` when it lands without hitting, or hits a wall. **All the explanatory comments from M1 were deleted.**
- `the_level.tscn`: the 6 TargetDummies are replaced by 6 Civilians; HUD gets counter, combo bar and confetti nodes; `ComboManager` and `HitFeelManager` added; the street floor rect moved down 22 px (-78..122 instead of -100..100).
- `project.godot`: `Events` autoload added.

**Removed:** nothing. `TargetDummy` still exists but is no longer in the level.

**Untouched:** camera, ammo, dash, thrower, health, hurtbox, wall, stats, `TASKS.md`, `HANDOFF_M1.md`, `CLAUDE.md`. `Art/` is empty.

**Behavior now:** civilians wander, flee when the player is within 130 px, and go down (snow-angel square) on a hit. Counter shows `KALAN OYUNCU: civilians+1`. Every hit adds to the combo; 3 hits in a row start Snow Fever (6 s, player 35% faster, yellow bar, confetti). A miss or 3.2 s idle resets the streak. Each hit gives a short freeze and a screen shake.

## 2. M2 tasks vs the code

| Task | Status | Notes |
|---|---|---|
| 2.1 Civilian | **Partial** | Wander/flee/down work. **Stun and knockback are unreachable:** `Health` is forced to 1 (script and scene), so any hit downs the civilian before the stun/knockback code runs. Even if it did, `_can_see_player()` flips a stunned civilian straight back to Flee. `down_duration` is unused. |
| 2.2 Event bus + counter | **Done** | Works through signals. Counter starts at 7 only because 6 civilians are placed; ties to level layout. |
| 2.3 Combo bar | **Partial** | Fills and decays, but `combo_full` is emitted only when Snow Fever starts, so "bar full" and "Fever" are the same thing. |
| 2.4 Snow Fever | **Done, but off-spec** | Triggers at **3** hits (`hits_to_fill`), TASKS says **5**. Speed boost and confetti present. The "music-speed signal" is missing (`snow_fever_changed` only). |
| 2.5 Ultimate | **Missing in practice** | `player_ultimate.gd` exists and looks reasonable, but no `Player.tscn` node uses it. It also adds its own `ultimate` input action in code, which is not in `project.godot`. It only works during Fever, not on a "full bar" that exists separately. |
| 2.6 Hit feedback | **Done** | Hit-stop, shake and flash exist; values in `GameFeel`. The `.tres` is empty, so values come from script defaults. |
| Level-clear loop (mentioned by coordinator) | **Missing** | Nothing happens when the last civilian falls. |

Not in M2 but relevant: only 6 civilians placed (plan: 15, done in 4.6).

## 3. M1 items 1.8 and 1.9
- **1.8 survived.** `Hurtbox`, `Health`, layers, `_spent` anti-double-hit and wall-stop are intact. The dummy is unused, but civilians exercise the same path.
- **1.9 changed.** The "6 dummies" test floor is now 6 civilians, and the floor rectangle was shifted so there is a 22 px gap under the top buildings. Walls, crates and end caps are unchanged. Neither 1.8 nor 1.9 was ever confirmed by Saroz in the old copy, so retest both.

## 4. Coding-standard issues and bugs (honest list)

**Bugs**
1. Ultimate not attached (above). One-line fix once approved: add a `PlayerUltimate` child to `Player.tscn` and an `ultimate` action in `project.godot`.
2. Stun/knockback dead code (above). Needs a design call: civilians with health above 1, or drop stun for civilians and keep it for fighters.
3. `HitFeelManager` sets `camera.offset` every frame to shake, and resets it to zero when idle. Fine today, but it will fight any future use of `offset` on `GameCamera`.
4. Hit-stop uses `await` inside a node. If the scene is reloaded mid-freeze (player death in M3), `Engine.time_scale` can stay at 0.05. Reset it in `_exit_tree`.
5. `Events.target_hit` is emitted from `Civilian`, not from the snowball or hurtbox. Fighters will not feed the combo unless they copy that line. It belongs in one place.

**Standards**
- **Events must be signals only:** `Events` holds state (`snow_fever_active`, `combo_is_full`). Move state to `ComboManager` or the later `GameState`.
- **No Tick/polling:** `ComboManager._process` runs every frame for decay and fever; `HitFeelManager._process` runs always. Use Timers and Tweens (and `set_process(false)` when idle).
- **Call down, signal up / self-contained scenes:** `Civilian` finds the player through a group set only in `the_level.tscn`, so `Civilian.tscn` alone (F6) never flees. `PlayerUltimate` reaches up through `get_parent()`. Level layout hard-coded in `Civilian.street_bounds`.
- **Data in Resources:** `ComboManager`, `PlayerUltimate` and the confetti hold tuning numbers in script exports and literals (1920/540 screen positions, `damage >= 5` as an "is ultimate" test). `civilian_stats.tres` and `default_game_feel.tres` are empty shells.
- **Defensive checks and null guards:** many `is_instance_valid` / `== null` checks in `civilian.gd` and `hit_feel_manager.gd`. Use typed `@export` references instead.
- **Comments:** all of `snowball.gd`'s comments were removed. Restore the intent comments.
- **UI built in code:** `combo_bar.gd` creates its Label and styleboxes in `_ready`. Also the HUD label is positioned at x -9 with scale 1.5, not anchored top-centre as its doc comment says; check it on screen.
- Housekeeping: finished `tools/` one-shots still in repo; `TASKS.md` unchanged; no HANDOFF.

## 5. Suggested next steps (nothing changed yet)
1. Attach the ultimate and decide the fever/bar design (3 or 5 hits; is the Ultimate gated by Fever or by a separate bar).
2. Decide how stun/knockback should work for civilians, then fix 2.1.
3. Add the level-clear state (all civilians down). This probably belongs to its own section.
4. One cleanup pass on the standards list above, then write `HANDOFF_M2.md`.

## 6. Git setup done
Added a Godot 4 `.gitignore` (ignores `.godot/`, exports, Mono output, editor clutter; keeps `.import` and `.uid`) and extended `.gitattributes` (LF for text, binary for art/audio). No `git init`, no commit, no push.

# HANDOFF M1 -> M2

## Built (all greybox, M1 sections 1.0 to 1.9)
- 1.0 Pixel look: `GameCamera` integer zoom (`zoom_level`, default 4), nearest filter on `TheLevel`.
- 1.1 Movement: `Player` (CharacterBody2D, Floating mode), `PlayerStats`, feet-only collision.
- 1.2 Aiming: `PlayerAim` (world-space mouse direction, marker).
- 1.3 Camera: follow + smoothing + cursor look-ahead + `world_bounds` limits + mouse-wheel zoom (3 to 6).
- 1.4 / 1.6 Throwing: `PlayerThrower` (tap on release, hold 0.25 s = charged throw, slows player), `Snowball`, `SnowballStats` (tap and charged `.tres`), `ChargeIndicator`.
- 1.5 Ammo: `PlayerAmmo` (6 slots, 1.2 s reload, no throwing while reloading), `AmmoTray` HUD.
- 1.7 Dash: `PlayerDash` (fixed 80 px, wall-aware, 0.7 s cooldown), `DashTrail`.
- 1.8 Hits: `Hurtbox`, `Health`, `TargetDummy`, `Wall`. Snowballs stop on walls and hurtboxes, never hit the thrower (layers), no double hits.
- 1.9 Test floor: 2400 px street in `the_level.tscn` (6 dummies, 2 crates, end caps, DebugGrid).
- Full file list, tuning values and rules: `Docs/PROJE_REHBERI_TR.md` (Turkish onboarding guide).

## How to test
F5 runs `scenes/the_level.tscn`. WASD, mouse aim, left click (tap / hold), R, Space, mouse wheel.

## Status at handoff
- Confirmed working by Saroz: 1.0 to 1.7, camera start fix, dash trail.
- **Not yet confirmed by Saroz: 1.8 (hit detection) and 1.9 (street test floor).** Test these first.

## Decisions
- Map is a side-scrolling street, two-way scrolling (`Docs/CHANGE_street_map.md`). Strip height 270 (min zoom 4) or 360 (min zoom 3) is undecided, pending the artists.
- Physics interpolation is ON in project.godot (needed against flicker).
- Standing permission: the M1 thread may edit scripts it created; older files and project settings still need asking.

## Open items
- Delete the finished one-shot scripts in `tools/` (needs Saroz's OK).
- Apply the proposed street edits to `TASKS.md` (needs Saroz's OK). Copy the coding rules into `Docs/CLAUDE.md` (offered, not done).
- Snowballs are added to `current_scene`; Saroz suggested a "Snowballs" root node.
- Hurtbox covers the full body; shrink if hits feel too generous. Snowballs stop at a wall's base.
- Saroz wants a thin fighter slice early (3.1 to 3.3) after civilians and player health.

## Gotcha for the next thread
`device_commit_files` right after editing a file in /mnt/project-files can upload the old content while reporting "written". Wait about 10 s after writing, commit, then stage the file back and check its size.

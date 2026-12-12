# HANDOFF M0 (planning) -> M1

## What was done
Planning only, no game code yet. Produced and synced into `C:\Godot\Projects\beta-jam-3\Docs\`:
- `GDD.md` (English, with decisions), `GDD_tr.docx` (original, Turkish), `TASKS.md` (milestones M1 to M6), `CLAUDE.md` (project rules).

## Project state (local folder)
- Godot 4.7, GDScript. `project.godot` already has viewport 1920x1080, stretch `canvas_items`, aspect `expand`, main scene `scenes/the_level.tscn` (an empty `Node2D` named `TheLevel`).
- Existing folders: `scenes/`, `scripts/autoloads/` (empty), `Art/`.
- No scripts yet. Do not edit `project.godot` without asking Saroz.

## Decisions to honour
- 16x32 player, feet at bottom-centre, collision only at the feet. Camera2D zoomed in (default 4, one exported value); nearest filtering on the level root node.
- Controls: WASD move, mouse aim (world space), left tap = quick throw, left hold = charge big throw (slows player), right click = circle ultimate (M2), Space = fixed-distance dash, R = refill 6-slot tray (can move and dash while reloading). No snow gathering.
- Enemies: civilians flee (M2), fighters chase and throw back, tankier (M3). Dying is the fail state. Mini-boss cut.
- One giant map sprite, one connected world, no tilemap (M4).
- Ending: VUR / VURMA, black "THE END", then interactive psychiatric room where the player is the doctor (M5).
- Collision layers: player, civilian, fighter, player-projectile, enemy-projectile, world.

## M1 scope (see TASKS.md for done-criteria)
1.0 pixel look (camera zoom + nearest filter), 1.1 movement, 1.2 aiming, 1.3 camera follow, 1.4 tap throw, 1.5 ammo tray and reload, 1.6 hold-charge throw, 1.7 dash, 1.8 hit detection with dummies (`Hurtbox`, `Health`), 1.9 test floor.
Saroz also wants to try the `Fighter` early: after 1.1 to 1.5 and 1.8 exist, build a thin fighter slice (M3.1, 3.2) only if Saroz confirms.

## Working rules (from the workflow skill)
- Local folder first: the project is at `C:\Godot\Projects\beta-jam-3`. Request folder access at the start and write straight into it. Never hand off zips.
- Build one section, then STOP so Saroz can test in the editor (Saroz may ask to batch several).
- New scripts are fine. Ask before editing existing scripts or project settings. Do not delete anything without asking.
- Scene setup: Saroz does not want to hand-build scenes. Write a one-shot Godot EditorScript that creates and wires the nodes; remove it once Saroz confirms it worked.
- Always list the required node and Inspector setup in the same message as the code, and explain new code system by system.
- Keep runtime state out of shared Resources; Resources hold data only.

## Open questions (not blocking M1)
- Map size in screens (decide after the M3 playtest).
- The doctor's option lines for the ending (before M5).
- Fighter count and layout (in M4).

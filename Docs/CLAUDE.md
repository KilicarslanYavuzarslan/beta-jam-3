# CLAUDE.md — betaJam3

- Godot 4.7, GDScript, 2D. Game jam, theme "snowball". Team: Saroz (programmer) + 2 artists.
- Follow the `godot-coding-standards` skill: static typing, call down / signal up, small component scenes, data in Resources, self-contained scenes, minimal autoloads (event bus `Events` and `GameState` only).
- Follow `milestone-game-dev-workflow`: build one TASKS.md section at a time, then stop so Saroz can test. New scripts are fine; ask before editing existing scripts or project settings.
- Design: `Docs/GDD.md` (English) and `Docs/GDD_tr.docx` (original). Plan: `Docs/TASKS.md`.
- Local project path: `C:\Godot\Projects\beta-jam-3`. `project.godot` already has a 1920x1080 viewport. Camera is zoomed in (default 4, one exported value); nearest filtering is set on the level root.
- Player 16x32, feet at bottom-centre, collision at the feet only.
- Collision layers: player, civilian, fighter, player-projectile, enemy-projectile, world.
- Greybox first: coloured boxes, no art needed.

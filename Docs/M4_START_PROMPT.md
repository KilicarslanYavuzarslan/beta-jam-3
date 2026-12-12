Start M4 for betaJam3 (Godot 4.7, GDScript, 2D game jam, theme "snowball", working title "Snowball Deception").

Use the skills `anthropic-skills:godot-coding-standards` and `anthropic-skills:milestone-game-dev-workflow`.

The real project is on Saroz's PC at `C:\Godot\Projects\beta-jam-3` (git repository, GitHub Desktop; never run git yourself, remind Saroz to commit after each confirmed section). Read the local `Docs/` files first: `CLAUDE.md`, `GDD.md`, `TASKS.md`, `HANDOFF_M2.md`, `HANDOFF_M3.md`, and `CHANGE_street_map.md` if present. Request access to the folder before writing code. Ask before editing `project.godot` or existing scripts you did not write in this thread.

Context: M3 is done (fighters, enemy snowballs, player health and death, off-screen sleeping, NPC sprites, sounds, health bar, main menu). `HANDOFF_M3.md` lists what exists, the collision layers (9 layers), tuned values and gotchas (disabled nodes do not hear areas, the fighter wake-up rect must stay bigger than the give-up distance, the player's hurtbox is on layer 9).

Task: M4 from TASKS.md (the giant map): 4.1 map sprite and bounds, 4.2 collision and navigation, 4.3 depth over a single sprite, 4.4 cover piles, 4.5 lemonade, 4.6 placement, 4.7 finding targets. Art is in `Art/` (`Çevre Design`: `map boş`, `binalar`, `polisli bina` are each 480x272, plus trees, bench, bush; sounds for bounce, lemonade and siren). Before coding: propose the architecture briefly, resolve the street/map layout questions (map size in screens, walk back left?, 270 or 360 strip height) with Saroz, and ask your clarifying questions. Flag anything that will not scale and suggest an MVP for anything too big. One section at a time, then stop and tell Saroz how to test it with the exact node and Inspector setup. No Tick-style polling: Timers, Tweens and signals. Data in Resources. Greybox is fine where art is missing.

Start by reading the docs, then post a short checklist and the proposal.

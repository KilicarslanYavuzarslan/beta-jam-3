Start M3 for betaJam3 (Godot 4.7, GDScript, 2D game jam, theme "snowball").

Use the skills `anthropic-skills:godot-coding-standards` and `anthropic-skills:milestone-game-dev-workflow`.

The real project is on Saroz's PC at `C:\Godot\Projects\beta-jam-3` and is a git repository (GitHub Desktop; do not run git init, commit or push yourself, Saroz does that). Read these in the local `Docs/` folder first: `CLAUDE.md`, `GDD.md`, `TASKS.md`, `HANDOFF_M2.md`. Request access to the folder before writing any code and write straight into it. Keep `Docs/` in sync.

Context: M2 (civilians, combo, Snow Fever, ultimate, game feel, level-clear screen) is done and play-tested by Saroz. `HANDOFF_M2.md` lists the collision layers, what changed, and what M3 must reuse (Civilian state machine and SightArea pattern, `Hurtbox.reports_hits`, `Snowball.reports_miss`, layer 5 for enemy snowballs).

Task: build M3 from TASKS.md as a thin slice first: 3.1 Fighter, 3.2 Fighter attack, 3.3 Player health and death, then 3.4 Off-screen processing. One section at a time, then stop and tell Saroz how to test it, including the exact node and Inspector setup. No Tick-style polling: use Timers, Tweens and signals. Data goes in Resources (`FighterStats`, player health values). Chase uses `NavigationAgent2D` on a hand-drawn `NavigationRegion2D`; keep it simple for the 2400 px test street. Remember snowballs fly at chest height (16 px above the feet).

Before coding, propose the architecture briefly and ask your clarifying questions (fighter health and damage, player health points, how dash i-frames should work). Be honest if something will not work, flag anything that will not scale, and suggest an MVP if a feature is too big. Saroz is the programmer and is learning, so explain each system briefly.

Rules: greybox only. New scripts are fine; ask before editing existing scripts you did not write in this thread or project settings. Write test with a headless Godot run when you can (`C:\Godot\Godot.exe.exe --headless --path .`).

Start by reading the docs, then post a short checklist and begin with 3.1.

Start M1 for betaJam3 (Godot 4.7, GDScript, 2D game jam, theme "snowball").

Use the skills `anthropic-skills:godot-coding-standards` and `anthropic-skills:milestone-game-dev-workflow`.

Project files are in the shared folder `/mnt/project-files/beta-jam-3/Docs/`: read `CLAUDE.md`, `GDD.md`, `TASKS.md` and `HANDOFF_M0.md` first. The real project is on Saroz's PC at `C:\Godot\Projects\beta-jam-3`: request access to that folder before writing any code, and write straight into it. Also keep `Docs/` there in sync.

Task: build M1 from TASKS.md (move, aim, throw, 6-slot tray, hold-charge, dash, hit detection, test floor), one section at a time, in order 1.0 to 1.9. After each section stop and tell Saroz how to test it, including the exact node and Inspector setup. Use a one-shot EditorScript for scene setup instead of asking Saroz to build scenes by hand, and remove it once he confirms.

Rules: greybox only (coloured boxes). New scripts are fine; ask before editing existing scripts or project settings (`project.godot` already has a 1920x1080 viewport, do not change it). Player is 16x32 with collision at the feet only, camera zoom default 4 as one exported value. Be honest if something will not work and flag bad habits. Saroz is the programmer and is learning, so explain each system briefly.

Start by reading the docs, then post a short checklist and begin with section 1.0.

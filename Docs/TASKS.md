# betaJam3 — TASKS

Source of truth for design: `GDD_tr.docx` (Turkish). Decisions made with Saroz after the GDD override it where they differ (see "Decisions").
Theme: **snowball**. Angled 3/4 top-down arcade shooter in Godot 4.7. WASD + mouse. Player (Leo) is 16x32. One giant hand-made map sprite, camera follows the player. Target screen 1920x1080.
Pitch: a cheerful winter-carnival snowball fight, until the last target is hit and the filter breaks: the player was using a real gun the whole time.

Rules: greybox first (coloured boxes, no art needed). Each section is small, testable alone (F6), with a done-criteria line. Build one section, stop, test in the editor, then go on. Core loop first, everything else after it feels good.

## Decisions
- No snow gathering. Ammo is a 6-slot tray, refilled with R.
- Reloading can be done while moving or dashing. Hold-charge slows the player.
- Left click: tap = quick throw (stuns), hold = charge a big throw (knockback). Right click: ultimate (circle AoE) when the combo bar is full; the bar decays over time. Space: fixed-distance dash. R: reload.
- Two target types: **civilians** (flee, 15 of them, GDD "townsfolk") and **fighters** (chase and fight back, tankier than civilians). Shielded mini-boss is cut for now (maybe later). Dying is the fail state.
- Lemonade power-up respawns; count is tuned to the map size.
- One connected world, no level loads. The reality layer shows only through shop-window reflections during play (and the ending).
- The final scene is interactive and the player takes the **doctor's** role: after the VUR / VURMA choice and "THE END", the psychiatric room is a visual-novel scene where the player picks the doctor's questions and replies, and Leo answers accordingly. Exact options to be written with Saroz.
- Resolution stays native 1920x1080 (already set in the local `project.godot`, no change needed). The camera is zoomed in close (Camera2D zoom, default 4, tunable) so 16x32 sprites are readable and the giant map is always larger than the view. UI is drawn at native 1080p.
- Local project: `C:\Godot\Projects\beta-jam-3` (existing folders: `scenes/`, `scripts/autoloads/`, `Art/`). Docs live in `Docs/` there.

## M1 — Move, aim, throw (greybox)
Goal: a 16x32 box moves on a flat test floor, aims at the cursor and throws snowballs from a 6-slot tray. It must feel good with only dummy targets.

- [ ] **1.0 Pixel look without a base-resolution change.** Window stays 1920x1080. Camera2D zoom is an integer (default 4), so a 16x32 sprite is 64x128 on screen and the camera sees 480x270 world pixels. Nearest filtering is set on the level root node (`texture_filter`), not in project settings.
  *Done when:* a 16x32 box looks crisp at 1920x1080 and the zoom can be changed from one exported value.
- [ ] **1.1 Movement.** `Player` scene (CharacterBody2D, 16x32 placeholder). 8-direction WASD with accel/decel. Stats in a `PlayerStats` Resource. Collision shape is a small box at the feet only.
  *Done when:* movement is smooth, stops without sliding, values tweakable in the `.tres`.
- [ ] **1.2 Aiming.** Aim direction comes from the mouse in world space (not screen space). A small aim marker (a line or dot) shows where it points. The player box faces the aim direction.
  *Done when:* aim is correct at any camera position and the marker follows the cursor.
- [ ] **1.3 Camera follow.** Camera2D follows the player with light smoothing and optional small look-ahead toward the cursor, with `limit_*` set from the map size and `zoom` from the single exported value in 1.0.
  *Done when:* the camera follows smoothly and never shows empty space past the map.
- [ ] **1.4 Tap throw.** `Snowball` scene (Area2D). Tap left click throws toward the cursor: fixed speed, max range, fire-rate cooldown. Arc effect: a small body offset plus a ground shadow. Stats in a `SnowballStats` Resource.
  *Done when:* snowballs fly to the cursor, land and vanish at range.
- [ ] **1.5 Ammo tray and reload.** 6-slot tray UI at the bottom-left, driven by an `ammo_changed(current, max)` signal. Each throw uses a slot. R starts a reload (timed, tunable), after which the tray is full. Moving and dashing stay allowed during reload. A click with an empty tray gives a small "empty" feedback.
  *Done when:* throws empty the tray, R refills it in the set time, and the player can move while reloading.
- [ ] **1.6 Hold-charge throw.** Holding left click starts a charge (visible bar or growing ball, tunable threshold and charge time). Movement slows while charging. Releasing throws a big, slower snowball that costs more ammo (`SnowballStats`: tap vs charged).
  *Done when:* a tap and a hold feel clearly different, charge slows the player, and releasing early gives the tap throw.
- [ ] **1.7 Dash.** Space dashes a fixed distance in the movement direction (aim direction if standing still), with a cooldown and a short dash trail. Values in `PlayerStats`.
  *Done when:* the dash covers a fixed distance, respects walls and the cooldown.
- [ ] **1.8 Hit detection with dummies.** Reusable `Hurtbox` and `Health` components. Dummy target boxes flash and emit `hit_taken`. Snowballs stop on walls. Collision layers: player, civilian, fighter, player-projectile, enemy-projectile, world.
  *Done when:* hits are clear, no double hits, and a snowball never hits its thrower.
- [ ] **1.9 Test floor.** A flat room larger than one screen with walls and 6 dummies.
  *Done when:* F5 starts straight into a place where every M1 mechanic can be tried.

## M2 — Civilians, combo and game feel (the fun loop)
Goal: the cheerful carnival works: hit civilians, build combos, feel the hits.

- [ ] **2.1 Civilian.** `Civilian` scene (16x32 box) with a small state machine: Idle, Wander, Flee, Down. Data in a `CivilianStats` Resource. A tap hit stuns, a charged hit knocks back. Down means lying flat ("snow angel" placeholder).
  *Done when:* civilians wander, flee from the player, get stunned or knocked back, and go down.
- [ ] **2.2 Event bus and counter.** Event bus Autoload (`Events`, signals only). A "KALAN OYUNCU: x" counter at the top, driven by signals.
  *Done when:* the counter goes down as civilians fall.
- [ ] **2.3 Combo bar.** Each hit fills the bar, which decays after a delay (tunable). Bar shown in the HUD, driven by signals.
  *Done when:* hits fill the bar, idling drains it, and it emits `combo_full`.
- [ ] **2.4 Snow Fever.** 5 hits in a row (streak resets on a miss or timeout) turns on a timed mode: higher move speed, confetti at the screen edges (placeholder particles), and a music-speed signal for later.
  *Done when:* a 5-hit streak starts the mode and it ends cleanly.
- [ ] **2.5 Ultimate.** Right click with a full bar: a giant snowball that deals a circle AoE at the cursor (limited range), knocking down everything in the circle. Reuses the Snowball scene scaled up.
  *Done when:* the ultimate empties the bar and knocks down civilians and fighters in the circle.
- [ ] **2.6 Hit feedback.** Hit-stop (about 0.05 s), light screen shake, hit flash. All values in one `GameFeel` Resource.
  *Done when:* every hit feels punchy and the values are tweakable without touching code.

## M3 — Fighters and death (the fail state)
Goal: the player can lose, so aiming and dashing matter.

- [ ] **3.1 Fighter.** `Fighter` scene (16x32 box, civilian-like colour). States: Idle, Wander, Chase, Attack, Down. Stats in a `FighterStats` Resource (health high enough to take several tap hits, speed, sight range, attack range, cooldown). Chase uses `NavigationAgent2D` on a hand-drawn `NavigationRegion2D`.
  *Done when:* a fighter spots the player, chases around obstacles and gives up when the player is far.
- [ ] **3.2 Fighter attack.** Fighters throw snowballs on the enemy-projectile layer, with a wind-up before throwing.
  *Done when:* fighters throw with a clear wind-up and their snowballs can hit the player.
- [ ] **3.3 Player health and death.** `Health` on the player, short invulnerability after a hit, a small health display at the bottom-left above the tray. Death fades out and restarts. Dash grants brief i-frames (a tunable on/off).
  *Done when:* the player can be hit, die and restart cleanly.
- [ ] **3.4 Off-screen processing.** Civilians and fighters outside the camera stop processing (`VisibleOnScreenNotifier2D`). Test with 15 civilians and 10 fighters.
  *Done when:* the frame rate is steady and only nearby targets run logic.

## M4 — The giant map
Goal: the real world to play in. One connected map, still greybox shapes.

- [ ] **4.1 Map sprite and bounds.** `TheLevel` holds one large map sprite (greybox: grid image). Camera limits come from the sprite size. Keep each side under 16384 px.
  *Done when:* the camera reaches every edge with no empty space.
- [ ] **4.2 Collision and navigation.** Walls and props are hand-placed collision shapes. The walkable area is one hand-drawn navigation polygon.
  *Done when:* the player and fighters are blocked by the shapes, and chasers path around them.
- [ ] **4.3 Depth over a single sprite.** Tall things (buildings, trees, lamp posts) are separate overlay sprites with `y_sort_enabled` and a feet-line origin, so the player can go behind them. The artists export them separately from the ground.
  *Done when:* the player draws behind and in front of the tall boxes correctly.
- [ ] **4.4 Cover piles.** Snow piles block the player and snowballs. Cheap version: a snowball that hits a pile bounces off at the mirrored angle.
  *Done when:* piles block movement and projectiles bounce predictably.
- [ ] **4.5 Lemonade.** Bottle pickups placed on the map (about one per 2 screens, tune later), respawning after a delay (`LemonadeData` Resource). Picking one turns the player's snowballs yellow for a time: hit targets panic, run into others and knock them down, with AoE.
  *Done when:* the pickup changes the snowball colour, the panic chain works, and the bottle respawns.
- [ ] **4.6 Placement.** Place 15 civilians and a first group of fighters around the map in a hand-made layout.
  *Done when:* a full playthrough from one end of the map to the other is possible.
- [ ] **4.7 Finding targets.** Edge-of-screen arrows or a small minimap of dots for the remaining civilians.
  *Done when:* the player can always tell where the nearest remaining civilian is.

## M5 — Reveal, final target and the interactive ending
Goal: the whole story path, with placeholder boxes and text.

- [ ] **5.1 Shop reflections.** `ReflectiveSurface` component on shop windows: when the player walks past, a fake reflection (placeholder box mirroring the player) shows Leo with a gun instead of a snowball. A swapped sprite triggered by proximity, not real reflection.
  *Done when:* walking past a window shows the gun reflection.
- [ ] **5.2 Last target and the choice.** When one civilian remains, it is the little brother (red scarf): the music slows and distorts (placeholder signal), he throws a small snowball, slow motion starts, and two big buttons appear: VUR / VURMA. Either one cuts to black with "THE END" and 3 seconds of silence. The choice is stored in `GameState` (Autoload, minimal).
  *Done when:* either button leads to the black screen and the choice is saved.
- [ ] **5.3 Dialogue system.** Text box driven by `DialogueLine` Resources, advanced by click or Space, with portrait slots (two coloured boxes for now). Supports `DialogueChoice` Resources (a prompt and up to 2 options, each pointing to the next lines).
  *Done when:* a conversation with a choice plays and stores the choice.
- [ ] **5.4 Psychiatric room scene.** `PsychRoom` scene (its own scene, runs alone with F6): cold blue tint, desk, doctor and Leo portraits. Plays the GDD dialogue, and the doctor's final line depends on VUR / VURMA.
  *Done when:* the full scene plays for both choices and then returns to restart.
- [ ] **5.5 Playing the doctor.** The player picks the doctor's lines from 2 options at a few points; Leo's answers and the ending caption/image depend on them. Placeholder results: 2 ending captions.
  *Done when:* the doctor's choices change Leo's replies and what is shown at the end.

## M6 — Polish and build
- Art swap-in (sprites, map, overlays, portraits), CC0 or team-made SFX and music.
- Layered audio: a very quiet gun-mechanism layer under the snowball sound, flashback sounds in the room.
- Music-speed change with Snow Fever, final slow, distorted music-box track.
- Main menu, pause, volume, credits, export, jam page.

## Open questions
- Write the doctor's option lines for 5.5 (how many choice points, what each option changes). Needed before M5.
- Mini-boss: cut for now. Revisit after M3 if time remains.
- Map size in screens. A giant map plus a 4 to 5 minute run means long walks; decide the size after the M3 playtest.
- Fighter count and layout (decide in 4.6).

## Scope flags
- Fighters (chase, throw, navigation, player death) are the biggest code risk of the game. Keep one `Fighter` scene and one `FighterStats` Resource. If time runs short, cut 4.7 first, then 4.4.
- A giant single map sprite is quick to produce but costs: depth (separate overlay sprites for tall things), collision and navigation (hand-placed), and walking time. Ask the artists for one flat map image plus separate overlay sprites.
- Characters are 16x32 with feet at the bottom-centre. Artists should lock this before drawing.
- The game is 4 to 5 minutes long, so story text stays short (the GDD dialogue as written).

## Notes
- (short notes per milestone go here)

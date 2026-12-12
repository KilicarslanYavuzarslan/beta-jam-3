# GDD — betaJam3 (working title: "Snowball Redemption", not final)

English working copy of `GDD_tr.docx` with the decisions made with Saroz. Where they differ, this file wins.

- **Genre:** 2D angled top-down (3/4) arcade shooter / psychological thriller. PC, keyboard + mouse.
- **Length:** 4 to 5 minutes, one sitting.
- **Screen:** 1920x1080, camera zoomed in close, following the player over a giant map.

## High concept
It looks like a cheerful, fast, funny winter-carnival snowball fight. The player hits people for combos, slides on ice, drinks lemonade and flattens crowds with a giant snowball. After the last target the character's fairy-tale filter breaks: the player had a real gun all along and caused a tragedy in the town square.

## Design pillars
1. **Ludo-narrative harmony.** The twist is carried by mechanics (reload tray as revolver cylinder, ricochet cover, shop-window reflections, lemonade as drugs), not only by a cutscene.
2. **Cut to black, then the truth.** The last choice shows no result. Black screen, "THE END", then the psychiatric room gives the truth.
3. **Low scope, high polish.** One map, one static room scene. Most time goes into game feel.

## Controls
| Input | Snowball world | Real world |
|---|---|---|
| WASD | move | move |
| Mouse | aim | aim |
| Left tap | quick throw (stuns) | single pistol shot |
| Left hold | charge a big throw, **slows the player** (knockback) | heavy ammo / shotgun |
| Right click | ultimate: giant snowball, **circle AoE** when the combo bar is full | uncontrolled burst / explosive |
| Space | dash, **fixed distance** | dodge |
| R | refill the 6-slot tray (can move and dash while reloading) | reload the 6-shot revolver |

No snow gathering. The tray is the only ammo.

## Game feel
- Hit-stop (about 0.05 s) and light screen shake on every hit.
- Combo bar: fills on hits, **decays** over time. Full bar enables the ultimate.
- Snow Fever: 5 hits in a row gives confetti at the screen edges, music about 20% faster and higher move speed.
- Yellow lemonade pickup (**respawns**, number tuned to the map): snowballs turn yellow, hit targets panic, run into others and knock them down (AoE). Real-world meaning: a drug that raises rage and fire rate.

## Targets
- **Civilians (15):** they flee. Snowball world: laugh, lie down and make a snow angel when hit. Real world: panicking civilians.
- **Fighters (new, tankier than civilians):** look like normal civilians (the snowball-fight memory), chase the player and throw snowballs back. Real world: armed or hostile people. Dying (player health at zero) is the fail state and restarts the run.
- **Cover piles:** snow piles that block movement and projectiles; the snowball bounces off ("pof"). Real world: police cars and overturned tables, with sparks and ricochet.
- **Shielded mini-boss:** cut for now, may return later.

## The reality layer
During play the real world shows only through **shop-window reflections**: walking past a shop, the reflection shows Leo holding a gun. Layered audio (a very quiet gun-mechanism sound under each snowball throw) comes in the polish milestone.

## Flow (target about 5 minutes)
1. **0:00 to 0:30** Play starts at once. Cheerful 8-bit music, arcade scoreboard "KALAN OYUNCU: 16".
2. **0:30 to 3:00** Chaos and fun: combos, ice dashes, lemonade, ultimate. Funny double-meaning speech bubbles ("Stop, kid, I have children!", "I'm covered in red, I'm so cold!").
3. **3:00 to 3:30** Last target and the choice. One person is left: Leo's little brother in a red scarf. Music slows into a distorted music box. He throws a small snowball, Leo smiles and aims. Time slows, two arcade buttons appear: **[ VUR ]** (shoot) or **[ VURMA ]** (don't shoot).
4. **3:30 to 3:40** Hard cut. Either choice: no result shown, image and sound cut off, black screen, "THE END" in a retro font, 3 seconds of silence.
5. **3:40 to 4:45** The psychiatric room (cold blue, a desk). Dialogue, now **interactive: the player is the doctor** and picks the doctor's lines from options; Leo answers accordingly. The scene's content follows the GDD dialogue:
   - Doctor: "Tell it again, Leo. What did you think you were doing in the square that day?"
   - Leo (smiling slightly): a big winter championship, snowballs, lemonade, giant balls, everyone fell and made snow angels.
   - Doctor (cold): it was summer, and there was no snowball, there was the gun from your father.
   - Leo's smile freezes: "No, I was just playing."
   - Doctor: "You shot 15 people. And the last one, when you stood in front of your brother... what did you do, Leo?"
   - Final line depends on the earlier VUR / VURMA choice: VUR, the doctor bows his head ("You pulled the trigger. You shot your brother too.") and a single gunshot echoes. VURMA, Leo whispers "The snowball... it melted, doctor. I couldn't throw it" and the doctor answers "You put the gun down. But for the others it was too late." and sirens are heard.
   - The doctor's option lines and how they change Leo's replies and the ending image are to be written (open question).

## Technical plan
- **Map:** one giant hand-made sprite, hand-placed collision, one navigation polygon, tall objects as separate overlay sprites for depth. No tilemap.
- **Characters:** 16x32, feet at bottom-centre, drawn neutral; the "real" look is a colour/shader/particle swap, not new sprites. Lemonade and the ultimate reuse the snowball (yellow, bigger).
- **Ending scene:** one static room scene with 2 portraits (doctor, Leo), a desk background and a click-to-advance dialogue box with choices.
- **Audio:** layered snowball throw sound with a quiet gun layer, flashback sounds in the room.

## Presentation checklist (for jurors)
- Do not mention the dark theme during the first 3 minutes of the demo.
- When VUR / VURMA appears, let a juror choose.
- "THE END" makes the room think it is over; the psychiatric room is the real shock.

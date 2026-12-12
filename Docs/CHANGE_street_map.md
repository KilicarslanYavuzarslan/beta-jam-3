# Change: the map is a side-scrolling street (decided in the M1 thread)

**Decision (Saroz):** the world is a long street. The camera moves only sideways. Buildings fill the top and bottom of the map. The player walks along the street to the right.

## What it means
- **Map art:** one long horizontal strip, not a giant square. The strip height is the view height at the widest zoom: 360 world px (1080 / zoom 3). Suggested length: 5 to 12 screens (2400 to 6000 px at 480 px per screen). Far below the 16384 px limit, and much less art to draw than a square map.
- **Camera:** `GameCamera.world_bounds` is the strip (M1 test floor: `Rect2i(0, -180, 2400, 360)`). At zoom 3 the camera cannot move vertically at all; at zoom 4 to 6 it moves a little up and down. Zoom-out is capped by the strip height (the minimum zoom must show no more than the strip).
- **Street:** walkable band about 200 px tall (y -100..100) inside a 360 px strip. Buildings are 80 px bands top and bottom, with collision at their base. Characters are 32 px tall, so the street is about 6 characters wide: dodging and the 80 px dash are mostly horizontal.
- **Test floor (1.9):** built as this street, 2400 px long, 6 dummies, 2 crates, end caps.

## Proposed TASKS.md edits (waiting for Saroz's OK)
- Decisions: "giant map" becomes "side-scrolling street".
- 1.9: street strip (done as above).
- 3.4: off-screen processing works along x.
- 4.1: one long strip sprite, 360 px high; camera limits from the sprite.
- 4.2: building bases and street edges as collision; the walkable navigation polygon is a long corridor (simpler).
- 4.3: buildings are overlay sprites above and below the street; props in the street y-sort.
- 4.6: place the 15 civilians and the fighters in zones along the street.
- 4.7: replace "find the nearest civilian" arrows with a "go right" arrow or a progress bar (arrows only if backtracking is allowed).
- Open question "map size in screens": answer with the strip length above.

## Open question
- Can the player walk back to the left (two-way scrolling), or is the left edge a "no return" that moves forward with the camera?
